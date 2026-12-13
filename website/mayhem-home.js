(() => {
  'use strict';
  const data = globalThis.MAYHEM_ROSTER;
  if (!data) return;
  const $ = id => document.getElementById(id);
  const make = (tag, cls, text) => {
    const el = document.createElement(tag);
    if (cls) el.className = cls;
    if (text !== undefined) el.textContent = text;
    return el;
  };
  const image = (src, alt, cls = '') => {
    const el = make('img', cls);
    el.src = src; el.alt = alt; el.width = 512; el.height = 512;
    el.loading = 'lazy'; el.decoding = 'async';
    return el;
  };
  const showHero = hero => {
    $('fighter-feature').style.setProperty('--fighter-color', hero.color);
    $('fighter-image').src = hero.image;
    $('fighter-image').alt = `${hero.name} mit ${hero.weapon_name}, aus dem Charakter-Renderer des Spiels`;
    $('fighter-name').textContent = hero.name;
    $('fighter-role').textContent = hero.role.toLocaleUpperCase('de-DE');
    $('fighter-description').textContent = hero.description.replaceAll('•', '·');
    $('fighter-hp').textContent = `${hero.hp} HP`;
    $('fighter-speed').textContent = hero.speed;
    $('fighter-weapon').textContent = hero.weapon_name;
    $('fighter-ability').textContent = hero.ability.name;
    $('fighter-ability-copy').textContent = hero.ability.description;
    $('fighter-cooldown').textContent = `${hero.ability.cooldown.toLocaleString('de-DE')} Sekunden Abklingzeit`;
    document.querySelectorAll('.hero-pick').forEach(button => button.setAttribute('aria-pressed', String(button.dataset.hero === hero.id)));
  };
  for (const hero of data.heroes) {
    const button = make('button', 'hero-pick'); button.type = 'button';
    button.dataset.hero = hero.id;
    button.setAttribute('aria-label', `${hero.name} auswählen: ${hero.role}`);
    button.setAttribute('aria-pressed', String(hero.id === 'sparky'));
    button.append(image(hero.image, ''), make('span', '', hero.name));
    button.addEventListener('click', () => showHero(hero));
    $('hero-roster').append(button);
  }
  showHero(data.heroes.find(hero => hero.id === 'sparky'));
  for (const enemy of data.enemies) {
    const card = make('details', 'enemy-card'); card.dataset.role = enemy.role;
    const summary = make('summary');
    summary.append(image(enemy.image, ''), make('h3', '', enemy.name), make('small', '', enemy.role));
    card.append(summary, make('p', '', enemy.description));
    $('enemy-grid').append(card);
  }
  document.querySelectorAll('[data-filter]').forEach(button => {
    button.addEventListener('click', () => {
      const filter = button.dataset.filter;
      let count = 0;
      document.querySelectorAll('.enemy-card').forEach(card => {
        card.hidden = filter !== 'Alle' && filter !== card.dataset.role;
        if (!card.hidden) count++;
      });
      document.querySelectorAll('[data-filter]').forEach(item => item.setAttribute('aria-pressed', String(item === button)));
      $('enemy-count').textContent = `${count} von ${data.enemies.length} Gegnerdarstellungen`;
    });
  });
  const featured = ['breaker-axel', 'scrapyard', 'frost'];
  const bosses = [...featured.map(id => data.bosses.find(boss => boss.id === id)), ...data.bosses.filter(boss => !featured.includes(boss.id))];
  bosses.forEach((boss, index) => {
    const card = make('article', 'boss-card'); card.hidden = index > 2; card.dataset.extra = String(index > 2);
    const copy = make('div', 'boss-info');
    const attacks = make('ul', 'attack-list'); attacks.setAttribute('aria-label', 'Angriffe');
    boss.attacks.forEach(attack => attacks.append(make('li', '', attack)));
    copy.append(make('p', 'eyebrow', boss.arena), make('h3', '', boss.name), make('p', '', boss.description), attacks);
    card.append(image(boss.image, `${boss.name}, Bossfigur aus dem Spiel`), copy);
    $('boss-grid').append(card);
  });
  $('boss-toggle').addEventListener('click', () => {
    const expanded = $('boss-toggle').getAttribute('aria-expanded') !== 'true';
    $('boss-toggle').setAttribute('aria-expanded', String(expanded));
    $('boss-toggle').textContent = expanded ? 'Bossauswahl verkleinern' : 'Alle 14 Bossprofile anzeigen';
    document.querySelectorAll('.boss-card[data-extra="true"]').forEach(card => card.hidden = !expanded);
  });
  for (const arena of data.arenas) {
    const item = make('li'); const details = make('details');
    details.append(make('summary', '', arena.name), make('p', '', arena.description)); item.append(details);
    $('arena-list').append(item);
  }
  const menuToggle = document.querySelector('.menu-toggle');
  const closeMenu = () => { menuToggle.setAttribute('aria-expanded', 'false'); $('nav-links').dataset.open = 'false'; };
  menuToggle.addEventListener('click', () => {
    const expanded = menuToggle.getAttribute('aria-expanded') !== 'true';
    menuToggle.setAttribute('aria-expanded', String(expanded)); $('nav-links').dataset.open = String(expanded);
  });
  document.querySelectorAll('#nav-links a').forEach(link => link.addEventListener('click', closeMenu));
  document.addEventListener('keydown', event => { if (event.key === 'Escape' && menuToggle.getAttribute('aria-expanded') === 'true') { closeMenu(); menuToggle.focus(); } });
  const heroVideo = $('hero-video'); const previewToggle = document.querySelector('.video-toggle');
  const reduce = matchMedia('(prefers-reduced-motion: reduce)');
  const updatePreviewLabel = () => {
    const label = heroVideo.paused ? 'Vorschau abspielen' : 'Vorschau pausieren';
    previewToggle.textContent = label; previewToggle.setAttribute('aria-label', label);
  };
  heroVideo.addEventListener('play', updatePreviewLabel); heroVideo.addEventListener('pause', updatePreviewLabel);
  previewToggle.addEventListener('click', () => { if (heroVideo.paused) heroVideo.play().catch(updatePreviewLabel); else heroVideo.pause(); });
  if (!reduce.matches && !(navigator.connection && navigator.connection.saveData)) heroVideo.play().catch(updatePreviewLabel);
  const onMotionChange = event => { if (event.matches) heroVideo.pause(); };
  if (reduce.addEventListener) reduce.addEventListener('change', onMotionChange);
  else reduce.addListener(onMotionChange);
  document.addEventListener('visibilitychange', () => { if (document.hidden) heroVideo.pause(); });
  $('watch-gameplay').addEventListener('click', () => {
    heroVideo.pause();
    $('gameplay-video').play().catch(() => { $('gameplay-video').focus(); });
  });
  $('gameplay-video').addEventListener('play', () => heroVideo.pause());
  const dialog = $('image-dialog'); let opener = null;
  document.querySelectorAll('.image-open').forEach(button => button.addEventListener('click', () => {
    opener = button;
    $('dialog-image').src = button.dataset.image;
    $('dialog-image').alt = button.querySelector('img').alt;
    $('image-caption').textContent = button.dataset.caption;
    if (typeof dialog.showModal === 'function') dialog.showModal();
    else window.open(button.dataset.image, '_blank', 'noopener');
  }));
  $('image-close').addEventListener('click', () => dialog.close());
  dialog.addEventListener('click', event => { if (event.target === dialog) { const rect = dialog.getBoundingClientRect(); if (event.clientX < rect.left || event.clientX > rect.right || event.clientY < rect.top || event.clientY > rect.bottom) dialog.close(); } });
  dialog.addEventListener('close', () => { if (opener) opener.focus(); });
})();
