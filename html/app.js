(() => {
  'use strict';

  const app = document.getElementById('app');
  const segments = document.getElementById('segments');
  const coreTitle = document.getElementById('coreTitle');
  const coreDescription = document.getElementById('coreDescription');
  const backButton = document.getElementById('backButton');
  const backIcon = document.getElementById('backIcon');
  const metryka = document.createElement('canvas').getContext('2d');
  metryka.font = '600 20px "Segoe UI", Arial, sans-serif';
  const svgNs = 'http://www.w3.org/2000/svg';

  const ICONS = {
    'shirt': '<path d="m8 3-5 3-2 5 4 2 2-3v11h10V10l2 3 4-2-2-5-5-3a4 4 0 0 1-8 0Z"/>',
    'radio': '<rect x="5" y="8" width="14" height="13" rx="2"/><path d="M8 8V3m8 9h.01M8 16h8m-8 2h8"/>',
    'tablet': '<rect x="4" y="2" width="16" height="20" rx="2"/><path d="M11 18h2"/>',
    'bell': '<path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9M10 21h4"/>',
    'circle': '<circle cx="12" cy="12" r="9"/>',
    'user': '<path d="M20 21a8 8 0 0 0-16 0"/><circle cx="12" cy="8" r="4"/>',
    'user-round': '<circle cx="12" cy="8" r="4"/><path d="M5 21a7 7 0 0 1 14 0"/>',
    'car': '<path d="M5 17h14l1-6-2-5H6l-2 5 1 6Z"/><path d="M5 11h14M7 17v2m10-2v2M7 14h.01M17 14h.01"/>',
    'briefcase': '<rect x="3" y="7" width="18" height="14" rx="2"/><path d="M8 7V4h8v3M3 13c5 3 13 3 18 0M10 13h4"/>',
    'layout-grid': '<rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/>',
    'hand': '<path d="M8 13V6a1.5 1.5 0 0 1 3 0v5-7a1.5 1.5 0 0 1 3 0v7-6a1.5 1.5 0 0 1 3 0v7-4a1.5 1.5 0 0 1 3 0v7c0 5-3.2 7-7 7h-1c-2 0-3.7-.7-5-2l-4-4a1.7 1.7 0 0 1 2.4-2.4L8 15Z"/>',
    'x-circle': '<circle cx="12" cy="12" r="9"/><path d="m9 9 6 6m0-6-6 6"/>',
    'id-card': '<rect x="2" y="4" width="20" height="16" rx="2"/><circle cx="8" cy="10" r="2"/><path d="M4.7 17c.5-2 6.1-2 6.6 0M14 9h5M14 13h5"/>',
    'contact': '<rect x="3" y="3" width="18" height="18" rx="3"/><circle cx="9" cy="9" r="2"/><path d="M5 17c.2-3 7.8-3 8 0M16 8h3M16 12h3"/>',
    'power': '<path d="M12 3v9M7 5.7a9 9 0 1 0 10 0"/>',
    'door-open': '<path d="M4 21h16M6 21V4l12-2v19M18 4h2v17M14 12h.01"/>',
    'panels-top-left': '<rect x="3" y="3" width="18" height="18" rx="2"/><path d="M3 9h18M10 9v12"/>',
    'armchair': '<path d="M5 11V6a3 3 0 0 1 3-3h8a3 3 0 0 1 3 3v5M5 15h14M4 21v-4a3 3 0 0 1 3-3h10a3 3 0 0 1 3 3v4M7 21v-2m10 2v-2"/>',
    'gauge': '<path d="M5 19a9 9 0 1 1 14 0M12 13l4-4M4 19h16M12 13l-2 4"/>',
    'wrench': '<path d="M20 7a6 6 0 0 1-8 5l-8 8a2 2 0 1 1-3-3l8-8a6 6 0 0 1 7-8l-3 4 4 4 3-2Z"/>',
    'package': '<path d="m12 2 9 5v10l-9 5-9-5V7Z M3 7l9 5 9-5M12 12v10M7 4l9 5"/>',
    'arrow-down': '<path d="M12 3v18m-7-7 7 7 7-7"/>',
    'arrow-up': '<path d="M12 21V3m-7 7 7-7 7 7"/>',
    'arrow-left': '<path d="M19 12H5m7-7-7 7 7 7"/>',
    'arrow-right': '<path d="M5 12h14m-7-7 7 7-7 7"/>',
    'steering': '<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="2"/><path d="M3.5 9h17M12 14v7M5 9l5 3m9-3-5 3"/>',
    'badge-check': '<path d="m12 2 3 2 4-.2.5 4 2.5 3-2.5 3-.5 4-4-.2-3 2-3-2-4 .2-.5-4L2 11l2.5-3 .5-4 4 .2Z"/><path d="m8 11 3 3 5-5"/>',
    'shield': '<path d="m12 2 9 4v5c0 6-4 9-9 11-5-2-9-5-9-11V6Z"/><path d="m9 12 2 2 4-4"/>',
    'backpack': '<rect x="5" y="6" width="14" height="16" rx="4"/><path d="M9 6V4a3 3 0 0 1 6 0v2M5 12H3v6h2m14-6h2v6h-2M9 15h6v4H9Z"/>',
    'map': '<path d="m3 5 6-2 6 2 6-2v16l-6 2-6-2-6 2Z M9 3v16M15 5v16"/>',
    'smartphone': '<rect x="6" y="2" width="12" height="20" rx="2"/><path d="M10 18h4"/>',
    'smile': '<circle cx="12" cy="12" r="9"/><path d="M8 14c1 3 7 3 8 0M8 9h.01M16 9h.01"/>',
    'newspaper': '<path d="M4 4h16v16H4zM7 7h5v5H7zM15 7h2M15 10h2M7 15h10M7 18h10"/>'
  };

  let opened = false;
  let title = 'Menu główne';
  let hasBack = false;
  let current = [];
  let selecting = false;
  let closing = false;
  let generacja = 0;
  let nuiGotowe = false;
  let oczekujacyStan = null;
  let zamkniecieOdebrane = false;
  let otwarciePoZamknieciu = false;

  function makeSvg(tag, attrs = {}) {
    const element = document.createElementNS(svgNs, tag);
    for (const [name, value] of Object.entries(attrs)) element.setAttribute(name, String(value));
    return element;
  }

  function setAccent(value) {
    const hex = value.slice(1);
    const red = parseInt(hex.slice(0, 2), 16);
    const green = parseInt(hex.slice(2, 4), 16);
    const blue = parseInt(hex.slice(4, 6), 16);
    const luminance = (red * 299 + green * 587 + blue * 114) / 1000;
    const root = document.documentElement.style;
    root.setProperty('--accent', value);
    root.setProperty('--accent-rgb', `${red}, ${green}, ${blue}`);
    root.setProperty('--accent-ink', luminance > 150 ? '#111311' : '#ffffff');
  }

  function polar(radius, angle) {
    const radians = angle * Math.PI / 180;
    return {x: 420 + radius * Math.cos(radians), y: 420 + radius * Math.sin(radians)};
  }

  function wedgePath(start, end) {
    const outsideA = polar(336, start);
    const outsideB = polar(336, end);
    const insideB = polar(160, end);
    const insideA = polar(160, start);
    const large = end - start > 180 ? 1 : 0;
    return `M ${outsideA.x} ${outsideA.y} A 336 336 0 ${large} 1 ${outsideB.x} ${outsideB.y} L ${insideB.x} ${insideB.y} A 160 160 0 ${large} 0 ${insideA.x} ${insideA.y} Z`;
  }

  function limitText(value, limit = 24) {
    const valueText = String(value === null || value === undefined ? '' : value);
    return valueText.length > limit ? `${valueText.slice(0, limit - 1)}…` : valueText;
  }

  // Dopasuj do faktycznej szerokości tekstu, nie do liczby liter.
  function labelLines(value, maxWidth = 164) {
    const label = String(value === null || value === undefined ? '' : value).trim().replace(/\s+/g, ' ');
    const miesciSie = tekst => metryka.measureText(tekst).width <= maxWidth;
    if (miesciSie(label)) return [label];
    const skroc = tekst => {
      if (miesciSie(tekst)) return tekst;
      const znaki = Array.from(tekst);
      while (znaki.length && !miesciSie(znaki.join('').trimEnd() + '…')) znaki.pop();
      return znaki.join('').trimEnd() + '…';
    };
    const slowa = label.split(' ');
    if (slowa.length === 1 || !miesciSie(slowa[0])) return [skroc(label)];
    let wiersz = slowa.shift();
    while (slowa.length && miesciSie(`${wiersz} ${slowa[0]}`)) wiersz += ` ${slowa.shift()}`;
    return [wiersz, skroc(slowa.join(' '))];
  }

  function showPreview(item) {
    coreTitle.textContent = limitText(item.label, 24);
    coreDescription.textContent = limitText(item.opis || 'Wybierz opcję', 54);
  }

  function resetPreview() {
    coreTitle.textContent = title;
    coreDescription.textContent = current.length ? 'Wybierz akcję z koła' : 'Brak dostępnych opcji';
  }

  function addWedge(item, i, count) {
    const step = 360 / count;
    const gap = Math.min(0.9, step * 0.025);
    const offset = count === 1 ? -270 : -90;
    const start = offset + step * i + gap;
    const end = offset + step * (i + 1) - gap;
    const middle = (start + end) / 2;
    const group = makeSvg('g', {
      class: item.specjalna ? 'wedge wedge-special' : 'wedge',
      role: 'button',
      tabindex: '0',
      'aria-label': item.label
    });
    const path = makeSvg('path', {d: wedgePath(start, end), class: 'wedge-shape'});
    const punkt = polar(246, middle);
    const tresc = makeSvg('g', {class: 'wedge-content', 'aria-hidden': 'true',
      transform: `translate(${punkt.x},${punkt.y})`});
    const lines = labelLines(item.label);
    const icon = makeSvg('g', {class: 'wedge-icon', transform: `translate(-15,${lines.length === 2 ? -38 : -28}) scale(1.25)`});
    icon.innerHTML = Object.prototype.hasOwnProperty.call(ICONS, item.icon) ? ICONS[item.icon] : ICONS.circle;
    const label = makeSvg('text', {class: 'wedge-label'});
    lines.forEach((line, lineIndex) => {
      const text = makeSvg('tspan', {x: 0, y: (lines.length === 2 ? 9 : 19) + 22 * lineIndex});
      text.textContent = line;
      label.appendChild(text);
    });
    tresc.append(icon, label);
    group.append(path, tresc);
    group.addEventListener('mouseenter', () => showPreview(item));
    group.addEventListener('mouseleave', resetPreview);
    group.addEventListener('focus', () => showPreview(item));
    group.addEventListener('blur', resetPreview);
    group.addEventListener('click', () => select(item.id));
    group.addEventListener('keydown', event => {
      if (event.key === 'Enter' || event.key === ' ') {
        event.preventDefault();
        select(item.id);
      }
    });
    segments.appendChild(group);
  }

  function renderMenu(data) {
    if (!data) return;
    current = Array.isArray(data.items) ? data.items.slice(0, 8) : [];
    title = String(data.title || 'Menu główne');
    hasBack = !!data.canGoBack;
    backButton.setAttribute('aria-label', hasBack ? 'Wróć do poprzedniego menu' : 'Zamknij menu');
    backIcon.textContent = hasBack ? '←' : '×';
    segments.replaceChildren();
    current.forEach((item, index) => addWedge(item, index, current.length));
    resetPreview();
  }

  let ostatniBladNui = null;

  function post(endpoint, data = {}) {
    if (typeof GetParentResourceName !== 'function') return Promise.resolve({ok:true});
    return fetch(`https://${GetParentResourceName()}/${endpoint}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json; charset=UTF-8' },
      body: JSON.stringify(data)
    }).then(async response => {
      if (!response.ok) throw new Error(`HTTP ${response.status}`);
      const body = await response.text();
      if (!body.trim()) throw new Error('Pusta odpowiedź Lua NUI');
      const result = JSON.parse(body);
      ostatniBladNui = null;
      return result;
    }).catch(error => {
      const opis = String(error);
      if (ostatniBladNui !== opis) {
        console.error('[pn_radial] Błąd komunikacji NUI:', opis);
        ostatniBladNui = opis;
      }
      return {ok:false};
    });
  }

  function hideMenu() {
    app.hidden = true;
    app.setAttribute('aria-hidden', 'true');
    opened = false;
    selecting = false;
    closing = false;
    generacja += 1;
    segments.replaceChildren();
  }

  function showMenu() {
    app.hidden = false;
    app.setAttribute('aria-hidden', 'false');
    opened = true;
    closing = false;
  }

  function showState(data) {
    if (typeof data.accent === 'string' && /^#[0-9a-fA-F]{6}$/.test(data.accent)) {
      setAccent(data.accent);
    }
    renderMenu(data);
    showMenu();
  }

  async function select(id) {
    if (selecting || closing || !opened) return;
    selecting = true;
    const poprzednia = generacja;
    await post('wybierz', {id});
    if (poprzednia === generacja) selecting = false;
  }

  async function close() {
    if (!opened || closing) return;
    closing = true;
    oczekujacyStan = null;
    zamkniecieOdebrane = false;
    otwarciePoZamknieciu = false;
    const request = post('zamknij');
    // Never leave the overlay stuck if Lua has already lost track of its state.
    hideMenu();
    await request;
  }

  function back() {
    if (!opened || closing) return;
    if (hasBack) post('wroc');
    else close();
  }

  window.addEventListener('message', event => {
    const data = event.data;
    if (!data || data.action !== 'pn_radial:stan') return;
    if (data.otwarte === true && data.items && typeof data.items === 'object') {
      if (!nuiGotowe) {
        // Remember whether this open came after a closed startup message.
        oczekujacyStan = data;
        otwarciePoZamknieciu = zamkniecieOdebrane;
        return;
      }
      showState(data);
    } else if (data.otwarte === false) {
      if (!nuiGotowe) {
        zamkniecieOdebrane = true;
        oczekujacyStan = data;
        otwarciePoZamknieciu = false;
      } else {
        oczekujacyStan = null;
      }
      hideMenu();
    }
  });

  document.getElementById('clickOutside').addEventListener('click', close);
  backButton.addEventListener('click', back);
  document.addEventListener('keydown', event => {
    if (opened && event.key === 'Escape') {
      event.preventDefault();
      if (!event.repeat) close();
    }
  });

  // Po starcie CEF nie pokazuj niczego. Gotowość pozwala Lua obsłużyć
  // także żądanie otwarcia, które przyszło przed załadowaniem strony.
  async function zglosGotowosc() {
    for (let proba = 0; proba < 12; proba++) {
      const odpowiedz = await post('gotowe');
      if (odpowiedz && odpowiedz.ok) {
        nuiGotowe = true;
        const stan = oczekujacyStan;
        const noweOtwarcie = stan && stan.otwarte === true && otwarciePoZamknieciu;
        oczekujacyStan = null;
        zamkniecieOdebrane = false;
        otwarciePoZamknieciu = false;
        if (odpowiedz.otwarte === false) {
          if (noweOtwarcie) showState(stan);
          else hideMenu();
          return;
        }
        if (stan && stan.otwarte === true && stan.items && typeof stan.items === 'object') {
          showState(stan);
        } else if (stan) {
          hideMenu();
        }
        return;
      }
      await new Promise(resolve => setTimeout(resolve, 250));
    }
  }
  hideMenu();
  zglosGotowosc();
})();
