const express = require('express');
const cors = require('cors');
const { spawn } = require('child_process');
const path = require('path');
const fs = require('fs');
const crypto = require('crypto');

const app = express();
app.use(cors());
app.use(express.json());

const PORT = process.env.PORT || 4789;
const DOWNLOADS_DIR = path.join(__dirname, 'downloads');
if (!fs.existsSync(DOWNLOADS_DIR)) {
  fs.mkdirSync(DOWNLOADS_DIR, { recursive: true });
}

const jobs = new Map();

function sanitizeFilename(name) {
  return name.replace(/[<>:"/\\|?*\x00-\x1F]/g, '').trim().slice(0, 120) || 'kdev_media';
}

app.get('/api/health', (_req, res) => {
  res.json({ ok: true, service: 'K-DEV Music Download API', port: PORT });
});

// 1. Extraer metadatos reales de YouTube
app.post('/api/info', (req, res) => {
  const { url } = req.body || {};
  if (!url || typeof url !== 'string') {
    return res.status(400).json({ error: 'URL requerida.' });
  }

  const proc = spawn('yt-dlp', ['--dump-single-json', '--no-playlist', '--no-warnings', url]);
  let stdout = '';
  let stderr = '';

  proc.stdout.on('data', (chunk) => { stdout += chunk.toString(); });
  proc.stderr.on('data', (chunk) => { stderr += chunk.toString(); });

  proc.on('error', (err) => {
    res.status(500).json({
      error: `No se pudo ejecutar yt-dlp. Verifica que esté instalado en el PATH. (${err.message})`,
    });
  });

  proc.on('close', (code) => {
    if (code !== 0) {
      return res.status(422).json({
        error: stderr.trim() || 'No se pudo analizar el enlace de YouTube.',
      });
    }
    try {
      const data = JSON.parse(stdout);
      res.json({
        id: data.id || '',
        title: data.title || 'Sin título',
        uploader: data.uploader || data.channel || 'YouTube',
        duration: Number(data.duration || 0),
        thumbnail: data.thumbnail || '',
        webpageUrl: data.webpage_url || url,
      });
    } catch (e) {
      res.status(500).json({ error: 'Respuesta inválida de yt-dlp.' });
    }
  });
});

// 2. Iniciar descarga/conversión en segundo plano con progreso real
app.post('/api/download', (req, res) => {
  const { url, format = 'mp3', quality = '192', title = 'kdev_media' } = req.body || {};
  if (!url) {
    return res.status(400).json({ error: 'URL requerida.' });
  }

  const jobId = crypto.randomBytes(8).toString('hex');
  const safeBase = sanitizeFilename(title);
  const ext = format === 'mp4' ? 'mp4' : 'mp3';
  const outputTemplate = path.join(DOWNLOADS_DIR, `${safeBase}_${jobId}.%(ext)s`);
  const expectedFile = path.join(DOWNLOADS_DIR, `${safeBase}_${jobId}.${ext}`);

  const job = {
    id: jobId,
    status: 'running', // running | completed | error
    stage: 'Preparando descarga...',
    progress: 0,
    format: ext.toUpperCase(),
    quality: String(quality),
    title: safeBase,
    filePath: expectedFile,
    fileName: `${safeBase}.${ext}`,
    error: null,
  };
  jobs.set(jobId, job);

  let args;
  if (ext === 'mp3') {
    const bitrate = ['128', '192', '320'].includes(String(quality)) ? String(quality) : '192';
    args = [
      '--no-playlist',
      '--newline',
      '-x',
      '--audio-format', 'mp3',
      '--audio-quality', `${bitrate}K`,
      '-o', outputTemplate,
      url,
    ];
  } else {
    const height = ['720', '480', '360'].includes(String(quality)) ? String(quality) : '720';
    args = [
      '--no-playlist',
      '--newline',
      '-f', `bestvideo[height<=${height}][ext=mp4]+bestaudio[ext=m4a]/best[height<=${height}][ext=mp4]/best[height<=${height}]`,
      '--merge-output-format', 'mp4',
      '-o', outputTemplate,
      url,
    ];
  }

  const proc = spawn('yt-dlp', args);

  const parseLine = (line) => {
    const pctMatch = line.match(/(\d+(?:\.\d+)?)%/);
    if (pctMatch) {
      const pct = Math.min(99, Math.max(0, parseFloat(pctMatch[1])));
      job.progress = pct;
      job.stage = ext === 'mp3' ? 'Descargando audio...' : `Descargando video ${quality}p...`;
    }
    if (line.includes('[ExtractAudio]') || line.includes('[Merger]')) {
      job.progress = 96;
      job.stage = ext === 'mp3' ? 'Convirtiendo a MP3 con FFmpeg...' : 'Uniendo video y audio MP4...';
    }
  };

  proc.stdout.on('data', (chunk) => {
    chunk.toString().split(/\r?\n/).forEach(parseLine);
  });
  proc.stderr.on('data', (chunk) => {
    const text = chunk.toString();
    text.split(/\r?\n/).forEach(parseLine);
  });

  proc.on('error', (err) => {
    job.status = 'error';
    job.error = `Error al iniciar yt-dlp: ${err.message}`;
  });

  proc.on('close', (code) => {
    if (code === 0 && fs.existsSync(expectedFile)) {
      job.status = 'completed';
      job.progress = 100;
      job.stage = 'Completado';
    } else {
      job.status = 'error';
      job.error = job.error || 'No se pudo completar la descarga. Verifica yt-dlp y ffmpeg.';
    }
  });

  res.json({ jobId });
});

// 3. Consultar progreso en tiempo real
app.get('/api/progress/:jobId', (req, res) => {
  const job = jobs.get(req.params.jobId);
  if (!job) {
    return res.status(404).json({ error: 'Trabajo no encontrado.' });
  }
  res.json(job);
});

// 4. Descargar archivo resultante al dispositivo
app.get('/api/file/:jobId', (req, res) => {
  const job = jobs.get(req.params.jobId);
  if (!job || job.status !== 'completed' || !fs.existsSync(job.filePath)) {
    return res.status(404).json({ error: 'Archivo no disponible.' });
  }
  res.download(job.filePath, job.fileName);
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`K-DEV Music Backend escuchando en http://127.0.0.1:${PORT}`);
});
