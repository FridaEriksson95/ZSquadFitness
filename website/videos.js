// The list is kept up to date from the YouTube channel by a Cloud Function.
// The section stays hidden if there are no clips or the request fails.
(async () => {
  const url = 'https://firestore.googleapis.com/v1/projects/zsquadfitness/databases/(default)/documents/settings/youtube';
  const grid = document.querySelector('[data-videos]');
  try {
    const res = await fetch(url);
    if (!res.ok) return;
    const values = (await res.json()).fields?.videos?.arrayValue?.values || [];
    const videos = values
      .map((v) => v.mapValue?.fields || {})
      .map((f) => ({id: f.id?.stringValue, title: f.title?.stringValue || ''}))
      .filter((v) => v.id && /^[\w-]+$/.test(v.id))
      .slice(0, 6);
    if (!videos.length) return;

    for (const video of videos) {
      const figure = document.createElement('figure');
      figure.className = 'video';
      const button = document.createElement('button');
      button.className = 'video-play';
      button.type = 'button';
      button.setAttribute('aria-label', `Spela ${video.title}`);
      button.style.backgroundImage = `url(https://i.ytimg.com/vi/${video.id}/hqdefault.jpg)`;
      // Nothing is loaded from YouTube until the visitor chooses a clip
      button.addEventListener('click', () => {
        const iframe = document.createElement('iframe');
        iframe.src = `https://www.youtube-nocookie.com/embed/${video.id}?autoplay=1&rel=0`;
        iframe.title = video.title;
        iframe.allow = 'autoplay; encrypted-media; picture-in-picture; fullscreen';
        iframe.allowFullscreen = true;
        button.replaceWith(iframe);
      });
      const caption = document.createElement('figcaption');
      caption.textContent = video.title;
      figure.append(button, caption);
      grid.append(figure);
    }
    document.getElementById('koreografier').hidden = false;
    document.querySelector('[data-videos-link]').hidden = false;
  } catch (_) {
    // Leave the section hidden
  }
})();
