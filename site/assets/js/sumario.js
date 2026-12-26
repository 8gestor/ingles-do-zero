/*
 * sumario.js — menu lateral do site de inglês.
 *
 * `extras` = as páginas do site (cada uma abre no quadro do leitor). Chave `f` = arquivo; `id` = nome na URL (#id);
 * `pane` = seção da Biblioteca (ingles.html) que o item abre. Menu simplificado a pedido do autor (26/12): só Biblioteca e Manual.
 * As seções Leitor/Subir PDF, Progresso, Vocabulário e Configurações continuam na página; para voltar ao menu, basta uma linha aqui.
 * Para acrescentar uma página nova, basta incluir uma linha aqui.
 * Títulos em inglês (TITLES_EN / CATEGORIES_EN, pela chave `id`) valem quando o idioma de leitura é EN.
 */
const extras = [
    { id: "ingles", t: "Biblioteca", f: "ingles.html", pane: "lib", cat: "ESTUDO DE INGLÊS" },
    { id: "manual-biblioteca", t: "Manual da Biblioteca", f: "manual-biblioteca.html", cat: "AJUDA" }
];

const TITLES_EN = {
    "ingles": "Library",
    "manual-biblioteca": "Library Manual"
};
const CATEGORIES_EN = {
    "ESTUDO DE INGLÊS": "ENGLISH STUDY",
    "AJUDA": "HELP"
};