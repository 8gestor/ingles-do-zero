/*
 * ingles-voz-worker.js — gera o áudio da voz neural (Piper) fora do processo que desenha a tela: sem isto, cada frase congelava o
 * teleprompter por até 2,3 s. Recebe { id, voiceId, text } e devolve { id, blob } ou { id, error }. O texto não sai do aparelho.
 */
let lib = null;
const sessions = {};
let chain = Promise.resolve();
async function gerar(voiceId, text, stretch) {
    if (!lib) {
        self.__ORT_URL = new URL('../vendor/piper/ort.min.js', import.meta.url).href;      // um worker não lê o importmap da página
        lib = await import('../vendor/piper/piper-tts-web.js');
    }
    if (!sessions[voiceId]) {
        if ((await lib.stored()).indexOf(voiceId) < 0) throw new Error('modelo ausente');     // nunca baixar escondido
        sessions[voiceId] = lib.TtsSession.create({ voiceId }).catch((e) => { delete sessions[voiceId]; throw e; });
    }
    const s = await sessions[voiceId];
    s.ddStretch = stretch || 1;
    return s.predict(text);
}
self.onmessage = (ev) => {
    const { id, voiceId, text, stretch } = ev.data;
    chain = chain.then(() => gerar(voiceId, text, stretch)).then((blob) => self.postMessage({ id, blob }), (e) => self.postMessage({ id, error: String((e && e.message) || e) }));
};
