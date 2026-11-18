import { useEffect, useRef, useState } from 'react';
import { ChevronDown, ChevronUp } from 'lucide-react';
import { img } from '../lib/data';

const fallbackImages = [img.about, img.hero, img.garden];

export default function RoomShowcase({ rooms }) {
  const section = useRef(null);
  const frame = useRef(null);
  const track = useRef(null);
  const [active, setActive] = useState(0);
  const roomImages = [...new Set(rooms.map(room => room.image_url).filter(Boolean))];
  const images = [...new Set([...roomImages, ...fallbackImages])].slice(0, 3);

  useEffect(() => {
    const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)');
    let pendingFrame = 0;

    function update() {
      pendingFrame = 0;
      const sectionBounds = section.current.getBoundingClientRect();
      const frameBounds = frame.current.getBoundingClientRect();
      const travel = sectionBounds.height - frameBounds.height;
      const offset = parseFloat(getComputedStyle(frame.current).top);
      const progress = Math.max(0, Math.min(1, (offset - sectionBounds.top) / travel));
      const position = progress * (images.length - 1);
      const index = Math.round(position);

      track.current.style.transform = `translate3d(0, ${-(reducedMotion.matches ? index : position) * 100}%, 0)`;
      setActive(index);
    }

    function scheduleUpdate() {
      if (!pendingFrame) pendingFrame = requestAnimationFrame(update);
    }

    update();
    window.addEventListener('scroll', scheduleUpdate, { passive: true });
    window.addEventListener('resize', scheduleUpdate);
    reducedMotion.addEventListener('change', scheduleUpdate);

    return () => {
      cancelAnimationFrame(pendingFrame);
      window.removeEventListener('scroll', scheduleUpdate);
      window.removeEventListener('resize', scheduleUpdate);
      reducedMotion.removeEventListener('change', scheduleUpdate);
    };
  }, [images.length]);

  function goToImage(index) {
    const bounds = section.current.getBoundingClientRect();
    const frameHeight = frame.current.getBoundingClientRect().height;
    const offset = parseFloat(getComputedStyle(frame.current).top);
    const top = window.scrollY + bounds.top - offset;
    const behavior = window.matchMedia('(prefers-reduced-motion: reduce)').matches ? 'instant' : 'smooth';
    window.scrollTo({
      top: top + (bounds.height - frameHeight) * index / (images.length - 1),
      behavior,
    });
  }

  return (
    <section className="room-showcase" ref={section} aria-labelledby="room-showcase-title"
      style={{ '--showcase-count': images.length }}>
      <div className="room-showcase-frame" ref={frame}>
        <div className="room-showcase-track" ref={track} aria-hidden="true">
          {images.map(url => <img key={url} src={url} alt="" decoding="async" />)}
        </div>
        <div className="room-showcase-copy">
          <h2 id="room-showcase-title">Rooms &amp; Suites at Queenswood Cottage</h2>
          <a href="/rooms">Explore</a>
        </div>
        <div className="room-showcase-controls" role="group" aria-label="Room images">
          <button type="button" aria-label="Previous image" disabled={active === 0}
            onClick={() => goToImage(active - 1)}><ChevronUp size={22} /></button>
          <div className="room-showcase-indicator" aria-hidden="true">
            <span style={{ height: `${100 / images.length}%`, top: `${active * 100 / images.length}%` }} />
          </div>
          <button type="button" aria-label="Next image" disabled={active === images.length - 1}
            onClick={() => goToImage(active + 1)}><ChevronDown size={22} /></button>
        </div>
      </div>
    </section>
  );
}
