import { describe, expect, it } from 'vitest';
import { applyDomLanguage } from '../i18n';

describe('PT <-> EN i18n DOM translation engine', () => {
  it('translates Library, Admin, ratings, relative times and placeholders to EN and restores PT cleanly', () => {
    document.body.innerHTML = `
      <div>
        <h1>A minha biblioteca</h1>
        <p>Datasets que descarregaste ou para os quais tens acesso</p>
        <span id="rating">BOM · 1,00</span>
        <span id="time">há 50 min</span>
        <span id="badge">pedido aprovado</span>
        <span id="admin">Painel de administração</span>
        <input id="search" placeholder="Pesquisar datasets, tags, utilizadores…" />
      </div>
    `;

    applyDomLanguage('en');
    expect(document.querySelector('h1')?.textContent).toBe('My library');
    expect(document.querySelector('p')?.textContent).toBe('Datasets you downloaded or have access to');
    expect(document.getElementById('rating')?.textContent).toBe('GOOD · 1,00');
    expect(document.getElementById('time')?.textContent).toBe('50 min ago');
    expect(document.getElementById('badge')?.textContent).toBe('approved request');
    expect(document.getElementById('admin')?.textContent).toBe('Administration panel');
    expect(document.getElementById('search')?.getAttribute('placeholder')).toBe('Search datasets, tags, users…');

    applyDomLanguage('pt');
    expect(document.querySelector('h1')?.textContent).toBe('A minha biblioteca');
    expect(document.getElementById('rating')?.textContent).toBe('BOM · 1,00');
    expect(document.getElementById('time')?.textContent).toBe('há 50 min');
    expect(document.getElementById('search')?.getAttribute('placeholder')).toBe('Pesquisar datasets, tags, utilizadores…');
  });
});
