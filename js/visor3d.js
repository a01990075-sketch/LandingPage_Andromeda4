import * as THREE from './vendor/three.module.min.js';
import { STLLoader } from './vendor/STLLoader.js';
import { OrbitControls } from './vendor/OrbitControls.js';
import { mergeVertices } from './vendor/BufferGeometryUtils.js';

const root = document.getElementById('visor3d');
if (root) {
  const canvasWrap = root.querySelector('.v3-canvas');
  const info = root.querySelector('.v3-info');
  const btns = root.querySelectorAll('[data-pieza]');
  const rotBtn = root.querySelector('[data-rot]');
  const piezas = {
    ojiva:  { url: 'assets/modelos/ojiva.stl',  color: 0x8735f5, rotX: -Math.PI / 2, t: 'Ojiva', d: 'Pieza 01 · PLA Aero · 100 mm de largo, 28 mm de diámetro', smooth: true },
    portamotor: { url: 'assets/modelos/portamotor.stl', color: 0xb98cff, rotX: -Math.PI / 2, t: 'Porta-motor', d: 'Pieza 04 · PLA Aero', smooth: true },
    aletas: { url: 'assets/modelos/aletas.stl', color: 0x00efe7, rotX: 0,             t: 'Aletas delta', d: 'Pieza 05 · PLA Aero · 40 mm en la raíz', smooth: false }
  };
  let renderer, scene, camera, controls, mesh, auto = true, started = false;
  const cache = {};

  function init() {
    try {
      renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true });
    } catch (e) { canvasWrap.innerHTML = '<p class="v3-err">Tu navegador no pudo iniciar el visor 3D.</p>'; return false; }
    renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
    canvasWrap.appendChild(renderer.domElement);
    scene = new THREE.Scene();
    camera = new THREE.PerspectiveCamera(35, 1, 0.1, 2000);
    scene.add(new THREE.HemisphereLight(0xcfd8ff, 0x1a1040, 1.1));
    const k = new THREE.DirectionalLight(0xffffff, 2.2); k.position.set(120, 160, 140); scene.add(k);
    const r = new THREE.DirectionalLight(0x00efe7, 1.1); r.position.set(-140, -40, -120); scene.add(r);
    controls = new OrbitControls(camera, renderer.domElement);
    controls.enableDamping = true; controls.dampingFactor = .08; controls.autoRotate = true; controls.autoRotateSpeed = 2.2;
    controls.enablePan = false;
    controls.addEventListener('start', () => { controls.autoRotate = false; });
    new ResizeObserver(resize).observe(canvasWrap); resize();
    renderer.setAnimationLoop(() => { controls.update(); renderer.render(scene, camera); });
    return true;
  }
  function resize() {
    const w = canvasWrap.clientWidth, h = canvasWrap.clientHeight; if (!w || !h) return;
    renderer.setSize(w, h, false); camera.aspect = w / h; camera.updateProjectionMatrix();
  }
  function load(key) {
    const p = piezas[key];
    if (cache[key]) return Promise.resolve(cache[key]);
    return new Promise((ok, fail) => new STLLoader().load(p.url, g => {
      g.deleteAttribute('normal');
      if (p.smooth) { g.deleteAttribute('uv'); g = mergeVertices(g, 0.01); }
      g.computeVertexNormals();
      g.rotateX(p.rotX); g.computeBoundingBox();
      const c = new THREE.Vector3(); g.boundingBox.getCenter(c); g.translate(-c.x, -c.y, -c.z);
      g.computeBoundingSphere(); cache[key] = g; ok(g);
    }, undefined, fail));
  }
  async function show(key) {
    const p = piezas[key];
    btns.forEach(b => b.setAttribute('aria-pressed', b.dataset.pieza === key));
    info.innerHTML = '<strong>' + p.t + '</strong><span>' + p.d + '</span>';
    try {
      const g = await load(key);
      if (mesh) { scene.remove(mesh); mesh.material.dispose(); }
      mesh = new THREE.Mesh(g, new THREE.MeshStandardMaterial({ color: p.color, metalness: .15, roughness: .42, flatShading: !p.smooth, side: THREE.DoubleSide }));
      scene.add(mesh);
      const rad = g.boundingSphere.radius, d = rad / Math.sin(THREE.MathUtils.degToRad(camera.fov / 2)) * 1.05;
      camera.near = rad / 50; camera.far = rad * 40; camera.updateProjectionMatrix();
      camera.position.set(d * .55, d * .35, d * .75); controls.target.set(0, 0, 0);
      controls.minDistance = rad * 1.4; controls.maxDistance = rad * 8;
      controls.autoRotate = auto; controls.update();
    } catch (e) { info.innerHTML = '<span>No se pudo cargar el modelo.</span>'; }
  }
  btns.forEach(b => b.addEventListener('click', () => show(b.dataset.pieza)));
  rotBtn.addEventListener('click', () => {
    auto = !auto; controls.autoRotate = auto;
    rotBtn.setAttribute('aria-pressed', auto); rotBtn.textContent = auto ? 'Pausar giro' : 'Girar solo';
  });
  new IntersectionObserver((es, o) => { if (es[0].isIntersecting && !started) { started = true; o.disconnect(); if (init()) show('ojiva'); } }, { rootMargin: '200px' }).observe(root);
}
