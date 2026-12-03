import { useCallback, useEffect, useRef, useState } from "react";
import { useLocation, useNavigate } from "react-router-dom";
import SpeedTest from "@cloudflare/speedtest";
import logo from "../assets/logo.png";
import Formcliente from "../components/Formcliente";
import GridScan from "../components/GridScan";
import PlanCheckout from "../components/PlanCheckout";
import StarBorder from "../components/StarBorder";
import ThemeToggle from "../components/ThemeToggle";
import VariableProximity from "../components/VariableProximity";
import useTheme from "../hooks/useTheme";
import { obtenerPlanesPublicos, obtenerTotalClientesActivos } from "../services/api";
import { showInfoAlert } from "../utils/alerts";

function AnimatedStat({ value, prefix = "", suffix = "", decimals = 0 }) {
	const [count, setCount] = useState(() =>
		window.matchMedia("(prefers-reduced-motion: reduce)").matches ? value : 0
	);
	const [isAnimating, setIsAnimating] = useState(false);
	const statRef = useRef(null);

	useEffect(() => {
		const element = statRef.current;
		if (!element) return;
		if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;

		let frameId;
		const animate = () => {
			setIsAnimating(true);
			let startTime;
			const duration = 1800;
			const update = (timestamp) => {
				if (startTime === undefined) startTime = timestamp;
				const progress = Math.min((timestamp - startTime) / duration, 1);
				const easedProgress = 1 - (1 - progress) ** 4;
				setCount(value * easedProgress);

				if (progress < 1) {
					frameId = window.requestAnimationFrame(update);
				} else {
					setCount(value);
					setIsAnimating(false);
				}
			};

			frameId = window.requestAnimationFrame(update);
		};

		if (typeof IntersectionObserver === "undefined") {
			animate();
			return () => window.cancelAnimationFrame(frameId);
		}

		const observer = new IntersectionObserver(([entry]) => {
			if (!entry.isIntersecting) return;
			observer.disconnect();
			animate();
		}, { threshold: 0.5 });

		observer.observe(element);
		return () => {
			observer.disconnect();
			window.cancelAnimationFrame(frameId);
		};
	}, [value]);

	return (
		<strong ref={statRef} className={isAnimating ? "is-counting" : ""}>
			{prefix}{count.toFixed(decimals)}{suffix}
		</strong>
	);
}

const fixedPlanFeatures = [
	[
		"Router WiFi 5-8 dispositivos conectados",
		"Soporte técnico 24/7",
		"Sin permanencia mínima",
		"Instalación gratis",
		"Fibra Óptica",
	],
	[
		"Router WiFi 10-15 dispositivos conectados",
		"Soporte técnico 24/7",
		"Sin permanencia mínima",
		"Instalación gratis",
		"Fibra Óptica",
	],
	[
		"Router WiFi 20-30 dispositivos conectados",
		"Soporte prioritario 24/7",
		"Sin permanencia mínima",
		"Instalación gratis",
		"Fibra Óptica",
	],
];

const portalItems = [
	["▣", "Ver y descargar facturas", "Consulta y descarga tus facturas en PDF cuando lo necesites."],
	["▤", "Pago en línea seguro", "Paga fácil con tarjeta, PSE o efectivo, desde cualquier lugar."],
	["⚒", "Reportar fallas técnicas", "Reporta fallas y consulta tus tickets con soporte técnico."],
	["▥", "Estado del servicio", "Revisa tu conexión y consumo, o solicita un cambio de plan."],
];

function Home() {
	const location = useLocation();
	const navigate = useNavigate();
	const landingPageRef = useRef(null);
	const heroTitleRef = useRef(null);
	const speedTestRef = useRef(null);
	const speedTestSectionRef = useRef(null);
	const speedTestStartedRef = useRef(false);
	const initialLoadStartedAtRef = useRef(0);
	const [theme, toggleTheme] = useTheme();
	const [showClientLogin, setShowClientLogin] = useState(() => Boolean(location.state?.openClientLogin));
	const [selectedPlan, setSelectedPlan] = useState(null);
	const [plansState, setPlansState] = useState({ status: "loading", items: [], error: "" });
	const [plansReload, setPlansReload] = useState(0);
	const [activeClientsState, setActiveClientsState] = useState({ status: "loading", value: null, error: "" });
	const [isInitialLoading, setIsInitialLoading] = useState(true);
	const [speedTest, setSpeedTest] = useState({ status: "ready", progress: 0, download: 0, upload: 0, latency: 0, error: "" });

	useEffect(() => {
		initialLoadStartedAtRef.current = Date.now();
	}, []);

	useEffect(() => {
		if (!location.state?.openClientLogin) return;
		navigate(location.pathname, { replace: true, state: null });
	}, [location.pathname, location.state, navigate]);

	useEffect(() => {
		if (plansState.status === "loading" || activeClientsState.status === "loading") return undefined;

		const remainingLoaderTime = Math.max(0, 1800 - (Date.now() - initialLoadStartedAtRef.current));
		const timeout = window.setTimeout(() => setIsInitialLoading(false), remainingLoaderTime);
		return () => window.clearTimeout(timeout);
	}, [plansState.status, activeClientsState.status]);

	useEffect(() => {
		let isCurrent = true;

		obtenerTotalClientesActivos()
			.then((response) => {
				if (!Number.isInteger(response.clientes_activos) || response.clientes_activos < 0) {
					throw new Error("La respuesta del total de clientes no tiene el formato esperado.");
				}
				if (isCurrent) {
					setActiveClientsState({ status: "ready", value: response.clientes_activos, error: "" });
				}
			})
			.catch((error) => {
				if (isCurrent) {
					setActiveClientsState({
						status: "error",
						value: null,
						error: error.message || "No se pudo cargar el total de clientes activos.",
					});
				}
			});

		return () => {
			isCurrent = false;
		};
	}, []);

	useEffect(() => {
		let isCurrent = true;

		obtenerPlanesPublicos()
			.then((response) => {
				if (!Array.isArray(response.planes)) {
					throw new Error("La respuesta de planes no tiene el formato esperado.");
				}

				const items = response.planes.map((plan, index) => ({
					id: plan.id_plan,
					name: plan.nombre,
					down: plan.velocidad,
					up: plan.velocidad,
					price: `$${new Intl.NumberFormat("es-CO", { maximumFractionDigits: 0 }).format(Number(plan.precio))}`,
					features: fixedPlanFeatures[index] || fixedPlanFeatures[fixedPlanFeatures.length - 1],
					featured: index === 1,
				}));

				if (isCurrent) {
					setPlansState({ status: items.length ? "ready" : "empty", items, error: "" });
				}
			})
			.catch((error) => {
				if (isCurrent) {
					setPlansState({
						status: "error",
						items: [],
						error: error.message || "No se pudieron cargar los planes.",
					});
				}
			});

		return () => {
			isCurrent = false;
		};
	}, [plansReload]);

	useEffect(() => {
		const test = new SpeedTest({
			autoStart: false,
			measurements: [
				{ type: "latency", numPackets: 8 },
				{ type: "download", bytes: 1e5, count: 1, bypassMinDuration: true },
				{ type: "latency", numPackets: 8 },
				{ type: "download", bytes: 1e6, count: 4 },
				{ type: "upload", bytes: 1e6, count: 4 },
				{ type: "download", bytes: 1e7, count: 3 },
				{ type: "upload", bytes: 1e7, count: 3 },
			],
		});
		speedTestRef.current = test;

		const readResult = (results, getter) => {
			try {
				const value = results[getter]();
				return Number.isFinite(value) ? value : 0;
			} catch {
				return 0;
			}
		};
		const updateResults = (results) => setSpeedTest((current) => ({
			...current,
			download: Math.round(readResult(results, "getDownloadBandwidth") / 100000) / 10,
			upload: Math.round(readResult(results, "getUploadBandwidth") / 100000) / 10,
			latency: Math.round(readResult(results, "getUnloadedLatency")),
		}));

		test.onRunningChange = (running) => setSpeedTest((current) => ({ ...current, status: running ? "running" : current.status }));
		test.onResultsChange = ({ type }) => {
			const progressByType = { latency: 25, download: 65, upload: 90 };
			updateResults(test.results);
			setSpeedTest((current) => ({ ...current, progress: Math.max(current.progress, progressByType[type] || current.progress) }));
		};
		test.onFinish = (results) => {
			updateResults(results);
			setSpeedTest((current) => ({ ...current, status: "finished", progress: 100 }));
		};
		test.onError = (error) => setSpeedTest((current) => ({ ...current, status: "error", error: String(error) }));

		return () => {
			test.pause();
			speedTestRef.current = null;
		};
	}, []);

	const startSpeedTest = useCallback((automatic = false) => {
		const test = speedTestRef.current;
		if (!test || speedTest.status === "running") return;
		if (automatic && speedTestStartedRef.current) return;
		speedTestStartedRef.current = true;
		if (test.isFinished) test.restart();
		setSpeedTest({ status: "running", progress: 8, download: 0, upload: 0, latency: 0, error: "" });
		test.play();
	}, [speedTest.status]);

	useEffect(() => {
		const section = speedTestSectionRef.current;
		if (!section || typeof IntersectionObserver === "undefined") return;

		const observer = new IntersectionObserver(([entry]) => {
			if (!entry.isIntersecting) return;
			observer.disconnect();
			if (!speedTestStartedRef.current) startSpeedTest(true);
		}, { threshold: 0.15 });

		observer.observe(section);
		return () => observer.disconnect();
	}, [startSpeedTest]);

	useEffect(() => {
		const root = landingPageRef.current;
		if (!root) return undefined;
		const elements = root.querySelectorAll(
			".hero-copy, .hero-visual, .section-heading, .plan, .meter, .diagnostic-copy, .benefit, .portal-card, .footer-grid > div"
		);
		elements.forEach((element) => {
			element.classList.add("scroll-reveal");
			const siblingIndex = Array.from(element.parentElement.children).indexOf(element);
			element.style.setProperty("--reveal-delay", `${Math.min(siblingIndex * 90, 360)}ms`);
		});

		if (typeof IntersectionObserver === "undefined") {
			elements.forEach((element) => element.classList.add("is-visible"));
			return undefined;
		}

		const observer = new IntersectionObserver((entries) => {
			entries.forEach((entry) => {
				if (!entry.isIntersecting) return;
				entry.target.classList.add("is-visible");
				observer.unobserve(entry.target);
			});
		}, { threshold: 0.12, rootMargin: "0px 0px -35px 0px" });

		elements.forEach((element) => observer.observe(element));
		return () => observer.disconnect();
	}, [plansState.items.length]);

	const isTesting = speedTest.status === "running";
	const gaugeValue = speedTest.download || speedTest.upload || 0;
	const gaugeAngle = Math.min(90, Math.max(-90, -90 + (gaugeValue / 700) * 180));

	return (
		<div id="inicio" className="landing-page" data-theme={theme} ref={landingPageRef}>
			{showClientLogin && <Formcliente onClose={() => setShowClientLogin(false)} />}
			{selectedPlan && <PlanCheckout plan={selectedPlan} onClose={() => setSelectedPlan(null)} />}
			{isInitialLoading && (
				<div className="page-loader" role="status" aria-live="polite" aria-label="Cargando página">
					<div className="wifi-loader" aria-hidden="true">
						<svg className="circle-outer" viewBox="0 0 86 86">
							<circle className="back" cx="43" cy="43" r="40" />
							<circle className="front" cx="43" cy="43" r="40" />
							<circle className="new" cx="43" cy="43" r="40" />
						</svg>
						<svg className="circle-middle" viewBox="0 0 60 60">
							<circle className="back" cx="30" cy="30" r="27" />
							<circle className="front" cx="30" cy="30" r="27" />
						</svg>
						<svg className="circle-inner" viewBox="0 0 34 34">
							<circle className="back" cx="17" cy="17" r="14" />
							<circle className="front" cx="17" cy="17" r="14" />
						</svg>
						<div className="text" data-text="Cargando" />
					</div>
				</div>
			)}
			<style>{`
				.landing-page { --ink:var(--gc-ink); --orange:#ef7410; --gold:#ffb91f; --cream:var(--gc-page-bg); --paper:var(--gc-paper); --muted:var(--gc-muted); min-height:100vh; color:var(--gc-text); background:var(--gc-page-bg); font-family:"Inter", Arial, sans-serif; overflow-x:clip; transition:background-color .35s ease, color .35s ease; }
				.landing-page * { box-sizing:border-box; }
				.page-loader { --loader-front:#ff991c; --loader-back:#c3c8de; --loader-text:#414856; position:fixed; inset:0; z-index:20; display:grid; place-items:center; background:var(--gc-page-bg); }
				.wifi-loader { position:relative; display:flex; width:86px; height:86px; align-items:center; justify-content:center; border-radius:50%; }
				.wifi-loader svg { position:absolute; display:flex; align-items:center; justify-content:center; }
				.wifi-loader svg circle { position:absolute; fill:none; stroke-width:6px; stroke-linecap:round; stroke-linejoin:round; transform:rotate(-100deg); transform-origin:center; }
				.wifi-loader svg circle.back { stroke:var(--loader-back); }
				.wifi-loader svg circle.front, .wifi-loader svg circle.new { stroke:var(--loader-front); }
				.wifi-loader svg.circle-outer { width:86px; height:86px; }
				.wifi-loader svg.circle-outer circle { stroke-dasharray:62.75 188.25; }
				.wifi-loader svg.circle-outer circle.back { animation:circle-outer135 1.8s ease infinite .3s; }
				.wifi-loader svg.circle-outer circle.front { animation:circle-outer135 1.8s ease infinite .15s; }
				.wifi-loader svg.circle-outer circle.new { animation:circle-outer135 1.8s ease infinite; }
				.wifi-loader svg.circle-middle { width:60px; height:60px; }
				.wifi-loader svg.circle-middle circle { stroke-dasharray:42.5 127.5; }
				.wifi-loader svg.circle-middle circle.back { animation:circle-middle6123 1.8s ease infinite .25s; }
				.wifi-loader svg.circle-middle circle.front { animation:circle-middle6123 1.8s ease infinite .1s; }
				.wifi-loader svg.circle-inner { width:34px; height:34px; }
				.wifi-loader svg.circle-inner circle { stroke-dasharray:22 66; }
				.wifi-loader svg.circle-inner circle.back { animation:circle-inner162 1.8s ease infinite .2s; }
				.wifi-loader svg.circle-inner circle.front { animation:circle-inner162 1.8s ease infinite .05s; }
				.wifi-loader .text { position:absolute; bottom:-40px; display:flex; align-items:center; justify-content:center; text-transform:lowercase; font-weight:500; font-size:14px; letter-spacing:.2px; }
				.wifi-loader .text::before, .wifi-loader .text::after { content:attr(data-text); }
				.wifi-loader .text::before { color:var(--loader-text); }
				.wifi-loader .text::after { position:absolute; left:0; color:var(--loader-front); animation:text-animation76 3.6s ease infinite; }
				.landing-page[data-theme="dark"] .page-loader { --loader-back:#555d6d; --loader-text:#e0d9d2; }
				@keyframes circle-outer135 { 0% { stroke-dashoffset:25; } 25% { stroke-dashoffset:0; } 65% { stroke-dashoffset:301; } 80%,100% { stroke-dashoffset:276; } }
				@keyframes circle-middle6123 { 0% { stroke-dashoffset:17; } 25% { stroke-dashoffset:0; } 65% { stroke-dashoffset:204; } 80%,100% { stroke-dashoffset:187; } }
				@keyframes circle-inner162 { 0% { stroke-dashoffset:9; } 25% { stroke-dashoffset:0; } 65% { stroke-dashoffset:106; } 80%,100% { stroke-dashoffset:97; } }
				@keyframes text-animation76 { 0% { clip-path:inset(0 100% 0 0); } 50% { clip-path:inset(0); } 100% { clip-path:inset(0 0 0 100%); } }
				@media (prefers-reduced-motion: reduce) { .wifi-loader svg circle, .wifi-loader .text::after { animation:none !important; } }
				.landing-page h1, .landing-page h2, .landing-page h3, .landing-page h4, .landing-page h5 { font-family:"Exo 2", "Inter", sans-serif; }
				.hero-title-proximity { cursor:default; font-family:"Roboto Flex", "Exo 2", sans-serif !important; }
				.landing-page .hero-stats strong, .landing-page .price, .landing-page .popular, .landing-page .gauge-value, .landing-page .meter-stats strong { font-family:"Exo 2", "Inter", sans-serif; font-variant-numeric:tabular-nums; }
				.scroll-reveal { opacity:0; translate:0 28px; filter:blur(5px); transition:opacity .75s ease var(--reveal-delay, 0ms), translate .75s cubic-bezier(.2,.7,.2,1) var(--reveal-delay, 0ms), filter .75s ease var(--reveal-delay, 0ms); }
				.scroll-reveal.is-visible { opacity:1; translate:0 0; filter:blur(0); }
				.landing-page .hero-stats strong { transition:filter .45s ease; }
				.landing-page .hero-stats strong.is-counting { filter:blur(1.5px); }
				.landing-nav { height:88px; display:flex; align-items:center; gap:40px; padding:0 max(22px, calc((100% - 1165px) / 2)); background:rgba(255,254,250,.94); backdrop-filter:blur(16px); position:sticky; top:0; z-index:5; border-bottom:1px solid #eee8db; box-shadow:0 8px 26px #21160a08; }
				.landing-logo { width:205px; height:70px; object-fit:contain; filter:brightness(0); flex:0 0 auto; }
				.landing-logo { transition:transform .35s ease, filter .35s ease; }
				.landing-logo:hover { transform:scale(1.045); filter:brightness(0) drop-shadow(0 5px 5px #ef741044); }
				.landing-links { display:flex; align-items:center; gap:36px; margin-left:18px; }
				.landing-links a { position:relative; padding:34px 0 30px; color:#49443e; text-decoration:none; font-size:18px; font-weight:600; transition:color .28s ease; }
				.landing-links a::after { content:""; position:absolute; right:0; bottom:18px; left:0; height:3px; border-radius:3px; background:linear-gradient(90deg, var(--orange), var(--gold)); transform:scaleX(0); transform-origin:center; transition:transform .48s ease; }
				.landing-links a:hover, .landing-links a:focus-visible { color:#050505; }
				.landing-links a:hover::after, .landing-links a:focus-visible::after { transform:scaleX(1); }
				.portal-button, .primary-button { position:relative; isolation:isolate; overflow:hidden; border:0; border-radius:var(--star-border-radius, 10px); background:var(--ink); color:white; font-weight:700; cursor:pointer; padding:12px 24px; text-decoration:none; display:inline-flex; align-items:center; justify-content:center; transition:transform .25s ease, box-shadow .25s ease, background .25s ease; }
				.portal-button::after, .primary-button::after { content:""; position:absolute; z-index:-1; top:-80%; bottom:-80%; left:-45%; width:30%; background:linear-gradient(90deg, transparent, #ffffff50, transparent); transform:translateX(-220%) rotate(18deg); transition:transform .7s ease; }
				.portal-button:hover, .portal-button:focus-visible, .primary-button:hover, .primary-button:focus-visible { transform:translateY(-3px); box-shadow:0 12px 26px #ef741044; }
				.portal-button:hover::after, .portal-button:focus-visible::after, .primary-button:hover::after, .primary-button:focus-visible::after { transform:translateX(680%) rotate(18deg); }
				.portal-button { margin-left:auto; font-family:"Inter", Arial, sans-serif; letter-spacing:.01em; white-space:nowrap; }
				.hero { min-height:620px; position:relative; isolation:isolate; overflow:hidden; background:radial-gradient(ellipse at 78% 48%, #f1e7d7 0, transparent 38%), radial-gradient(ellipse at 13% 82%, #fff8df 0, transparent 30%), #fffefa; }
				.landing-page main > .hero { margin:-30px -30px 0; }
				.hero-grid-scan { position:absolute; inset:0; width:auto; height:auto; z-index:0; opacity:.52; pointer-events:none; transition:opacity .35s ease; }
				.hero-inner { max-width:1165px; min-height:620px; margin:auto; padding:58px 0 55px; position:relative; z-index:1; }
				.hero-layout { min-height:507px; display:grid; grid-template-columns:minmax(0, .92fr) minmax(390px, 1.08fr); align-items:center; gap:62px; }
				.hero-copy { position:relative; isolation:isolate; max-width:650px; }
				.hero-visual { position:relative; isolation:isolate; min-height:430px; }
				.hero-visual::before { content:""; position:absolute; z-index:-1; inset:8%; border-radius:50%; background:var(--orange); opacity:.14; filter:blur(72px); }
				.hero-visual img { display:block; width:100%; height:100%; min-height:430px; object-fit:cover; opacity:1; mix-blend-mode:normal; -webkit-mask-image:linear-gradient(90deg, transparent 0%, #000 12%, #000 88%, transparent 100%), linear-gradient(180deg, transparent 0%, #000 10%, #000 90%, transparent 100%); -webkit-mask-composite:source-in; mask-image:linear-gradient(90deg, transparent 0%, #000 12%, #000 88%, transparent 100%), linear-gradient(180deg, transparent 0%, #000 10%, #000 90%, transparent 100%); mask-composite:intersect; transition:transform .8s cubic-bezier(.2,.7,.2,1), filter .8s ease; animation:visual-float 7s ease-in-out infinite; }
				.hero-visual:hover img { transform:scale(1.035); filter:saturate(1.08) contrast(1.03); }
				@keyframes visual-float { 0%,100% { translate:0 0; } 50% { translate:0 -9px; } }
				.hero h1, .section-title { font-size:clamp(48px, 6vw, 78px); line-height:.96; letter-spacing:-3px; margin:0 0 25px; font-weight:900; }
				.accent { color:var(--orange); }
				.hero p { color:#433d37; font-size:20px; line-height:1.65; max-width:640px; margin:0 0 34px; text-shadow:0 1px 0 #fff8; }
				.hero-stats { display:flex; gap:48px; margin-top:28px; }
				.hero-stats strong { display:block; font-size:28px; }
				.hero-stats span { color:#514a43; font-size:15px; }
				.hero-stat-error { display:block; margin-top:3px; color:#9f2d1d; font-size:13px; }
				.section { position:relative; isolation:isolate; padding:72px 20px; background-color:var(--cream); background-image:linear-gradient(#ef741008 1px,transparent 1px),linear-gradient(90deg,#ef741008 1px,transparent 1px),radial-gradient(#ded5c4 1px, transparent 1px); background-size:44px 44px,44px 44px,22px 22px; }
				.section::after { content:""; position:absolute; z-index:-1; top:12%; right:-95px; width:230px; aspect-ratio:1; border:1px solid #ef741019; border-radius:50%; box-shadow:0 0 0 22px #ef741008,0 0 0 46px #ef741006; pointer-events:none; }
				.section-heading { text-align:center; max-width:720px; margin:0 auto 48px; }
				.eyebrow { display:inline-block; color:var(--orange); background:#fff0dd; border:1px solid #f6cf9d; border-radius:22px; padding:8px 16px; font-size:13px; font-weight:700; }
				.section-title { font-size:44px; letter-spacing:-1px; margin:20px 0 12px; }
				.section-subtitle { color:#49433d; font-size:18px; margin:0; }
				.plans { max-width:1165px; margin:auto; padding-top:28px; display:grid; grid-template-columns:repeat(3, 1fr); gap:14px; align-items:stretch; }
				.plan { position:relative; background:#fff; border:1px solid transparent; border-radius:22px; padding:30px 27px 27px; min-height:480px; box-shadow:0 12px 20px #21160a0d; display:flex; flex-direction:column; transition:transform .35s cubic-bezier(.2,.7,.2,1), box-shadow .35s ease, border-color .35s ease; }
				.plan::before { content:""; position:absolute; inset:0; border-radius:inherit; clip-path:inset(0 round 22px); pointer-events:none; opacity:0; background:radial-gradient(circle at 100% 0,#ffb91f22,transparent 34%); transition:opacity .35s ease; }
				.plan:hover::before, .plan:focus-within::before { opacity:1; }
				.plan.featured { background:var(--ink); color:white; transform:translateY(-12px); }
				.plan:not(.featured):hover, .plan:not(.featured):focus-within { transform:translateY(-8px); border-color:#f6cf9d; box-shadow:0 22px 38px #21160a1c; }
				.plan.featured:hover, .plan.featured:focus-within { transform:translateY(-16px); box-shadow:0 24px 42px #21160a35; }
				.plan .primary-button { transition:filter .2s ease, transform .2s ease; }
				.plan:hover .primary-button, .plan:focus-within .primary-button { filter:brightness(1.08); transform:translateY(-2px); }
				@media (prefers-reduced-motion: reduce) { .plan, .plan .primary-button { transition:none; } .plan:not(.featured):hover, .plan:not(.featured):focus-within, .plan.featured:hover, .plan.featured:focus-within, .plan:hover .primary-button, .plan:focus-within .primary-button { transform:none; } }
				.popular { position:absolute; top:-13px; left:50%; transform:translateX(-50%); background:linear-gradient(90deg, var(--gold), var(--orange)); color:white; border-radius:20px; padding:5px 20px; font-size:11px; font-weight:800; white-space:nowrap; }
				.plan h3 { font-size:18px; margin:0 0 12px; }
				.speed { display:flex; gap:8px; font-size:12px; margin-bottom:18px; }
				.speed span { padding:6px 10px; border-radius:15px; background:#fff1e5; color:var(--orange); }
				.featured .speed span { background:#493d14; color:var(--gold); }
				.price { color:var(--orange); font-size:clamp(30px, 3vw, 36px); font-weight:900; letter-spacing:-1.5px; line-height:1.1; margin:0 0 22px; }
				.price small { font-size:.45em; letter-spacing:0; white-space:nowrap; }
				.featured .price { color:var(--gold); }
				.plan ul { border-top:1px solid #eee6dc; padding:18px 0 0; margin:0 0 22px; list-style:none; flex:1; }
				.plan li { font-size:15px; margin:12px 0; color:#4e4945; }
				.featured li { color:#e7e1d8; }
				.plan li:before { content:"✓"; display:inline-grid; place-items:center; width:18px; height:18px; margin-right:9px; border-radius:50%; background:#fff0e4; color:var(--orange); font-size:11px; }
				.featured li:before { background:#574914; color:var(--gold); }
				.plan .primary-button { width:100%; border-radius:var(--star-border-radius, 11px); }
				.featured .primary-button { background:linear-gradient(90deg, var(--gold), var(--orange)); color:var(--ink); }
				.plans-message { grid-column:1 / -1; margin:0; text-align:center; color:#514a43; font-size:16px; }
				.plans-retry { display:block; margin:14px auto 0; }
				.diagnostic { background:#fff; }
				.diagnostic-grid { max-width:975px; margin:auto; display:grid; grid-template-columns:1fr 1.25fr; gap:80px; align-items:center; }
				.meter { position:relative; overflow:hidden; background:radial-gradient(circle at 50% 0,#ffb91f14,transparent 44%),#fcfaf4; border:1px solid #e5ded0; border-radius:22px; padding:28px 30px 24px; text-align:center; box-shadow:0 12px 20px #21160a12; transition:transform .35s ease, box-shadow .35s ease, border-color .35s ease; }
				.meter::after { content:""; position:absolute; top:-45%; left:0; width:100%; height:24%; pointer-events:none; background:linear-gradient(180deg,transparent,#ffb91f10,transparent); animation:meter-scan 6s ease-in-out infinite; }
				@keyframes meter-scan { 0%,15% { transform:translateY(-120%); } 75%,100% { transform:translateY(620%); } }
				.meter:hover { transform:translateY(-5px); border-color:#ef741066; box-shadow:0 20px 36px #21160a18,0 0 0 4px #ef74100c; }
				.meter-label { color:#514a43; font-weight:700; font-size:14px; letter-spacing:.06em; }
				.gauge { width:250px; height:142px; margin:17px auto 7px; position:relative; }
				.gauge svg { display:block; width:100%; height:100%; overflow:visible; }
				.gauge-track, .gauge-progress { fill:none; stroke-width:15; stroke-linecap:round; }
				.gauge-track { stroke:#e1d8c9; }
				.gauge-progress { stroke:var(--orange); stroke-dasharray:var(--gauge-progress) 1; transition:stroke-dasharray .5s ease; }
				.gauge-needle { position:absolute; z-index:1; left:calc(50% - 2px); bottom:14px; width:4px; height:83px; border-radius:5px; background:var(--orange); box-shadow:0 1px 3px #0006; transform-origin:50% 100%; transition:transform .5s ease; }
				.gauge-center { position:absolute; z-index:3; left:50%; bottom:7px; width:14px; height:14px; border-radius:50%; background:var(--ink); transform:translateX(-50%); }
				.gauge-value { position:absolute; z-index:2; left:0; right:0; bottom:22px; font-size:25px; font-weight:800; }
				.gauge-value small { color:#514a43; font-size:12px; letter-spacing:.08em; }
				.meter-stats { display:flex; justify-content:space-around; color:#49433d; font-size:14px; }
				.meter-stats strong { display:block; color:var(--orange); font-size:15px; margin-top:7px; }
				.speed-status { min-height:18px; margin:8px 0 0; color:#49433d; font-size:14px; }
				.speed-status.error { color:#a93620; }
				.diagnostic-copy .section-title { text-align:left; }
				.benefit { display:flex; gap:14px; padding:16px 18px; margin-top:14px; background:#fcfaf5; border:1px solid #e7dfd2; border-radius:13px; transition:transform .3s ease, border-color .3s ease, box-shadow .3s ease, background .3s ease; }
				.benefit:hover { transform:translateX(7px); border-color:#ef741077; background:#fffaf0; box-shadow:0 10px 24px #21160a0e; }
				.benefit-icon { display:inline-block; font-size:22px; transition:transform .35s cubic-bezier(.2,.8,.2,1); }
				.benefit:hover .benefit-icon { transform:scale(1.22) rotate(-8deg); }
				.benefit strong, .benefit span { display:block; }
				.benefit span { color:#49433d; font-size:16px; margin-top:4px; }
				.portal-section { padding-bottom:65px; }
				.portal-cards { max-width:1165px; margin:auto; display:grid; grid-template-columns:repeat(4, 1fr); gap:20px; align-items:stretch; }
				.portal-card { position:relative; isolation:isolate; overflow:hidden; width:100%; min-height:0; padding:28px; border:1px solid #ef74100a; border-radius:var(--star-border-radius, 24px); background:linear-gradient(145deg,#fff,#fffdfa); box-shadow:0 9px 17px #21160a0b; display:flex; flex-direction:column; align-items:flex-start; text-align:left; font:inherit; cursor:pointer; transition:transform .32s cubic-bezier(.2,.7,.2,1), box-shadow .32s ease, border-color .32s ease; }
				.portal-card::before { content:""; position:absolute; inset:auto -40% -75% auto; z-index:-1; width:190px; aspect-ratio:1; border-radius:50%; background:radial-gradient(circle,#ffb91f32,transparent 70%); opacity:0; transition:opacity .35s ease, transform .55s ease; }
				.portal-card::after { content:""; position:absolute; inset:0; border-radius:inherit; box-shadow:inset 0 0 0 1px var(--star-border-track); pointer-events:none; }
				.portal-card:hover { transform:translateY(-8px) scale(1.015); border-color:#ef741044; box-shadow:0 22px 42px #21160a18; }
				.portal-card:hover::before, .portal-card:focus-visible::before { opacity:1; transform:scale(1.45); }
				.portal-card:focus-visible { outline:3px solid var(--orange); outline-offset:4px; }
				.portal-icon { display:grid; place-items:center; width:64px; height:64px; flex:0 0 64px; margin-bottom:22px; background:#fff3e8; border-radius:18px; color:var(--orange); font-size:25px; transition:transform .35s cubic-bezier(.2,.8,.2,1), box-shadow .35s ease; }
				.portal-card:hover .portal-icon { transform:rotate(-8deg) scale(1.1); box-shadow:0 8px 18px #ef74102b; }
				.portal-card-title { display:block; font-size:16px; font-weight:500; margin:0 0 8px; }
				.portal-card-copy { display:block; color:#49433d; font-size:17px; line-height:1.55; transition:color .25s ease; }
				.portal-card:hover .portal-card-copy { color:#51463d; }
				.portal-banner { max-width:1165px; margin:46px auto 0; padding:42px; border-radius:23px; color:white; background:var(--ink); display:flex; align-items:center; justify-content:space-between; gap:25px; }
				.portal-banner h2 { margin:15px 0 8px; font-size:29px; }
				.portal-banner p { color:#e0d9d2; font-size:17px; margin:0 0 22px; }
				.portal-banner .eyebrow { background:#514315; border:0; color:var(--gold); }
				.banner-buttons { display:flex; gap:10px; }
				.secondary-button { background:#30302e; color:white; }
				.footer { background:var(--ink); color:#e0d9d2; padding:70px max(28px, calc((100% - 1165px) / 2)) 35px; border-top:3px solid var(--cream); }
				.footer-grid { display:grid; grid-template-columns:1.3fr 1fr 1fr 1.2fr; gap:55px; }
				.footer-grid > div { transition:transform .3s ease; }
				.footer-grid > div:hover { transform:translateY(-5px); }
				.footer a { transition:color .2s ease, transform .2s ease; }
				.footer a:hover { color:var(--gold); transform:translateX(4px); }
				.footer-logo { width:130px; filter:brightness(0) invert(1); margin-bottom:25px; }
				.footer h3 { color:white; font-size:16px; margin:8px 0 25px; }
				.footer p, .footer a, .footer button { color:#e0d9d2; line-height:1.6; font-size:16px; text-decoration:none; display:block; margin:0 0 13px; }
				.footer button { border:0; padding:0; background:transparent; text-align:left; cursor:pointer; font-family:inherit; }
				.footer-bottom { border-top:1px solid #32312f; margin-top:55px; padding-top:24px; display:flex; justify-content:space-between; gap:20px; color:#d0c8bf; font-size:15px; }
				.footer-bottom button { display:inline; margin:0; font-size:inherit; }
				.footer-bottom button:hover { color:var(--gold); }
				.footer-bottom button:focus-visible, .footer a:focus-visible, .footer button:focus-visible { outline:2px solid var(--gold); outline-offset:4px; }
				html { scroll-behavior:smooth; }
				.whatsapp { position:fixed; z-index:8; right:24px; bottom:20px; width:54px; height:54px; display:grid; place-items:center; border-radius:var(--star-border-radius, 12px); background:linear-gradient(180deg, #25d366 0%, #1ebf5c 100%); color:white; box-shadow:0 8px 22px rgba(37, 211, 102, 0.45); text-decoration:none; transition:transform .2s ease, box-shadow .2s ease; }
				.whatsapp:hover { transform:translateY(-2px); box-shadow:0 10px 28px rgba(37, 211, 102, 0.55); }
				.whatsapp svg { display:block; width:32px; height:32px; }
				.admin-access { position:fixed; left:12px; bottom:12px; z-index:9; padding:9px 14px; border-radius:8px; color:white; background:var(--ink); font-size:12px; font-weight:700; text-decoration:none; opacity:0; pointer-events:auto; transition:opacity .2s ease, transform .2s ease; transform:translateY(4px); }
				.admin-access-desktop { gap:8px; }
				.admin-access-mobile { display:none; }
				.admin-access:hover, .admin-access:focus-visible { opacity:1; transform:translateY(0); outline:2px solid var(--gold); outline-offset:3px; }
				@media (prefers-reduced-motion: reduce) { .scroll-reveal, .scroll-reveal.is-visible { opacity:1; translate:none; filter:none; transition:none; } .hero-visual img, .meter::after { animation:none; } .hero-visual img, .plan, .plan .primary-button, .portal-button, .primary-button, .meter, .benefit, .benefit-icon, .portal-card, .portal-icon, .portal-card::before, .footer-grid > div, .footer a, .landing-logo { transition:none; } .hero-visual:hover img, .plan:not(.featured):hover, .plan:not(.featured):focus-within, .plan.featured:hover, .plan.featured:focus-within, .plan:hover .primary-button, .plan:focus-within .primary-button, .portal-card:hover, .benefit:hover, .footer-grid > div:hover, .footer a:hover { transform:none; translate:none; } }
				@media (max-width:800px) { .landing-nav { height:78px; gap:12px; padding:0 18px; } .landing-logo { width:158px; height:60px; } .landing-links { display:none; } .portal-button { padding:11px 16px; font-size:13px; } .hero-inner { padding:48px 22px 55px; } .hero-layout { grid-template-columns:1fr; gap:34px; } .hero h1 { font-size:52px; } .hero-visual { min-height:300px; } .hero-visual img { min-height:300px; } .plans, .diagnostic-grid, .portal-cards, .footer-grid { grid-template-columns:1fr; } .plan.featured { transform:none; } .diagnostic-grid { gap:35px; } .diagnostic-copy .section-title { font-size:38px; } .portal-banner { margin:35px 0 0; padding:30px 24px; flex-direction:column; align-items:flex-start; } .footer-bottom { flex-direction:column; } }
				@media (max-width:768px) { .landing-page main > .hero { margin:-18px -18px 0; } }
				.landing-nav, .hero, .section, .footer { transition:background-color .35s ease, border-color .35s ease, color .35s ease; }
				.landing-links a, .hero h1, .hero p, .hero-stats strong, .hero-stats span, .section-title, .section-subtitle, .eyebrow, .plan h3, .plan li, .meter-label, .gauge-value, .meter-stats, .speed-status, .benefit strong, .benefit span, .portal-card-title, .portal-card-copy, .footer p, .footer a, .footer h3 { transition:color .3s ease; }
				.plan { transition:background-color .35s ease, color .35s ease, transform .35s cubic-bezier(.2,.7,.2,1), box-shadow .35s ease, border-color .35s ease; }
				.meter { transition:background-color .35s ease, color .35s ease, border-color .35s ease, transform .35s ease, box-shadow .35s ease; }
				.benefit { transition:background-color .3s ease, color .3s ease, border-color .3s ease, transform .3s ease, box-shadow .3s ease; }
				.portal-card { transition:background-color .32s ease, color .32s ease, border-color .32s ease, transform .32s cubic-bezier(.2,.7,.2,1), box-shadow .32s ease; }
				.landing-page[data-theme="dark"] { color:var(--gc-text); background:var(--gc-page-bg); }
				.landing-page[data-theme="dark"] .landing-nav { background:rgba(37,41,44,.94); border-bottom-color:var(--gc-border); box-shadow:0 8px 26px #00000030; }
				.landing-page[data-theme="dark"] .landing-logo { filter:brightness(0) invert(1); }
				.landing-page[data-theme="dark"] .landing-logo:hover { filter:brightness(0) invert(1) drop-shadow(0 5px 5px #ef741066); }
				.landing-page[data-theme="dark"] .landing-links a { color:#ded8d2; }
				.landing-page[data-theme="dark"] .landing-links a:hover, .landing-page[data-theme="dark"] .landing-links a:focus-visible { color:#fff; }
				.landing-page[data-theme="dark"] .theme-toggle { background:#303538; border-color:#4b5052; color:#ffc05a; }
				.landing-page[data-theme="dark"] .hero { background:radial-gradient(ellipse at 78% 48%,#3b3028 0,transparent 40%),radial-gradient(ellipse at 13% 82%,#ef74101c 0,transparent 32%),#23272a; }
				.landing-page[data-theme="dark"] .hero-grid-scan { opacity:.4; }
				.landing-page[data-theme="dark"] .hero-visual::before { opacity:.2; }
				.landing-page[data-theme="dark"] .hero-visual img { opacity:1; mix-blend-mode:normal; }
				.landing-page[data-theme="dark"] .hero p, .landing-page[data-theme="dark"] .section-subtitle { color:#f0ebe6; text-shadow:0 1px 2px #0006; }
				.landing-page[data-theme="dark"] .hero-stats span, .landing-page[data-theme="dark"] .meter-label, .landing-page[data-theme="dark"] .gauge-value small, .landing-page[data-theme="dark"] .meter-stats, .landing-page[data-theme="dark"] .speed-status { color:#e0d9d2; }
				.landing-page[data-theme="dark"] .section { background-color:var(--gc-page-bg); background-image:linear-gradient(#ef741012 1px,transparent 1px),linear-gradient(90deg,#ef741012 1px,transparent 1px),radial-gradient(rgba(255,255,255,.045) 1px,transparent 1px); }
				.landing-page[data-theme="dark"] .section::after { border-color:#ef741026; box-shadow:0 0 0 22px #ef74100c,0 0 0 46px #ef741008; }
				.landing-page[data-theme="dark"] .eyebrow { background:#3a2b20; border-color:#674122; }
				.landing-page[data-theme="dark"] .plan { background:var(--gc-surface); border-color:var(--gc-border); box-shadow:0 12px 24px #00000026; }
				.landing-page[data-theme="dark"] .plan.featured { background:#191c1e; border-color:#4a3a2a; color:#f7f3ef; box-shadow:0 16px 34px #00000040,0 0 24px #ef741014; }
				.landing-page[data-theme="dark"] .plan:not(.featured):hover, .landing-page[data-theme="dark"] .plan:not(.featured):focus-within { border-color:#ef741077; box-shadow:0 22px 38px #00000040; }
				.landing-page[data-theme="dark"] .plan ul { border-color:#45494b; }
				.landing-page[data-theme="dark"] .plan li { color:#d0cbc5; }
				.landing-page[data-theme="dark"] .featured li { color:#e7e1d8; }
				.landing-page[data-theme="dark"] .speed span { background:#3b2b20; }
				.landing-page[data-theme="dark"] .featured .speed span { background:#493d14; }
				.landing-page[data-theme="dark"] .plans-message { color:#e0d9d2; }
				.landing-page[data-theme="dark"] .diagnostic { background-color:#222629; }
				.landing-page[data-theme="dark"] .meter { background:radial-gradient(circle at 50% 0,#ffb91f12,transparent 44%),#292e31; border-color:var(--gc-border); box-shadow:0 12px 24px #00000030; }
				.landing-page[data-theme="dark"] .gauge-track { stroke:#52575a; }
				.landing-page[data-theme="dark"] .gauge-center { background:#f2efeb; }
				.landing-page[data-theme="dark"] .benefit { background:#292e31; border-color:#43484a; }
				.landing-page[data-theme="dark"] .benefit span { color:#e0d9d2; }
				.landing-page[data-theme="dark"] .benefit:hover { background:#332b24; border-color:#ef741077; }
				.landing-page[data-theme="dark"] .portal-card { background:linear-gradient(145deg,#2b3033,#25292c); border-color:#414649; box-shadow:0 9px 20px #00000024; color:#f2efeb; }
				.landing-page[data-theme="dark"] .portal-card-copy { color:#e0d9d2; }
				.landing-page[data-theme="dark"] .portal-card:hover .portal-card-copy { color:#f2efeb; }
				.landing-page[data-theme="dark"] .portal-icon { background:#3a2b20; }
				.landing-page[data-theme="dark"] .portal-banner { background:#191c1e; box-shadow:0 0 32px #ef741012; }
				.landing-page[data-theme="dark"] .footer { background:#191c1e; border-top-color:#34393b; }
				.landing-page[data-theme="dark"] .footer-bottom { border-top-color:#414649; }
				.landing-page[data-theme="dark"] .admin-access { background:#191c1e; }
				.landing-nav .theme-toggle { border-radius:var(--star-border-radius, 8px); }
				@media (max-width:800px) { .landing-nav { gap:8px; padding:0 12px; } .landing-logo { width:clamp(108px, 33vw, 150px); height:58px; } .portal-button { padding:10px 11px; font-size:12px; } }
				@media (max-width:380px) { .landing-nav { gap:6px; padding:0 10px; } .landing-logo { width:clamp(92px, 28vw, 108px); } .portal-button { padding:9px 8px; font-size:11px; } }
				@media (max-width:520px) {
					.hero-copy, .hero-visual, .section-heading, .plan, .portal-card, .portal-banner, .footer-grid > div { min-width:0; }
					.hero h1, .section-title, .plan h3, .plan li, .hero p, .section-subtitle, .portal-card-title, .portal-card-copy, .portal-banner h2, .portal-banner p, .footer p, .footer a, .footer-bottom span { overflow-wrap:anywhere; }
					.hero h1 { font-size:clamp(36px, 10vw, 48px); letter-spacing:-1.5px; line-height:1; }
					.section-title { font-size:clamp(30px, 8vw, 40px); letter-spacing:-.5px; line-height:1.08; }
					.hero p, .section-subtitle { font-size:clamp(15px, 4vw, 17px); line-height:1.55; }
					.hero-stats { flex-wrap:wrap; gap:18px 24px; }
					.hero-stats > div { min-width:0; }
					.hero-stats span { display:block; font-size:13px; overflow-wrap:anywhere; }
					.plan { padding:25px 20px 22px; }
					.speed { flex-wrap:wrap; }
					.speed span { max-width:100%; overflow-wrap:anywhere; }
					.portal-card-copy { font-size:15px; }
					.portal-banner h2 { font-size:clamp(23px, 6vw, 28px); }
					.footer-bottom { min-width:0; font-size:13px; }
				}
				@media (max-width:360px) {
					.hero h1 { font-size:34px; }
					.hero-inner { padding-right:16px; padding-left:16px; }
					.section { padding-right:14px; padding-left:14px; }
					.plan { padding-right:16px; padding-left:16px; }
				}
				.landing-bottom-nav { display:none; }
				@media (max-width:800px) {
					.landing-bottom-nav { position:fixed; z-index:10; right:0; bottom:0; left:0; height:calc(68px + env(safe-area-inset-bottom)); display:grid; grid-template-columns:repeat(4, minmax(0, 1fr)); padding:7px 8px env(safe-area-inset-bottom); border-top:1px solid var(--gc-border); background:rgba(255,254,250,.96); box-shadow:0 -8px 26px #21160a12; backdrop-filter:blur(16px); }
					.landing-bottom-nav a { display:flex; flex-direction:column; align-items:center; justify-content:center; gap:4px; min-width:0; border-radius:12px; color:var(--gc-muted); font-size:11px; font-weight:700; line-height:1; text-decoration:none; transition:color .2s ease, background-color .2s ease; }
					.landing-bottom-nav a:hover, .landing-bottom-nav a:focus-visible { color:var(--orange); background:#ef74100d; outline:none; }
					.landing-bottom-nav i { font-size:19px; line-height:1; }
					.landing-page[data-theme="dark"] .landing-bottom-nav { border-top-color:var(--gc-border); background:rgba(37,41,44,.96); box-shadow:0 -8px 26px #00000030; }
					.landing-page[data-theme="dark"] .landing-bottom-nav a { color:#ded8d2; }
					.landing-page[data-theme="dark"] .landing-bottom-nav a:hover, .landing-page[data-theme="dark"] .landing-bottom-nav a:focus-visible { color:#ffb84d; background:#ef741018; }
					.admin-access-desktop { display:none; }
					.admin-access-mobile { display:inline-flex; left:12px; bottom:calc(78px + env(safe-area-inset-bottom)); z-index:11; width:44px; height:44px; padding:0; border-radius:50%; font-size:0; opacity:.72; transform:none; }
					.admin-access-mobile i { font-size:17px; }
					.admin-access-mobile:hover, .admin-access-mobile:focus-visible, .admin-access-mobile:active { opacity:1; transform:translateY(0); }
					.whatsapp { bottom:calc(78px + env(safe-area-inset-bottom)); }
					.footer { padding-bottom:calc(99px + env(safe-area-inset-bottom)); }
				}
				@media (prefers-reduced-motion: reduce) { .theme-toggle, .theme-toggle svg, .landing-nav, .hero, .section, .footer, .landing-links a, .hero h1, .hero p, .hero-stats strong, .hero-stats span, .section-title, .section-subtitle, .eyebrow, .plan, .plan h3, .plan li, .meter, .meter-label, .gauge-value, .meter-stats, .speed-status, .benefit, .benefit strong, .benefit span, .portal-card, .portal-card-title, .portal-card-copy, .footer p, .footer a, .footer h3 { transition:none; } }
			`}</style>

			<header className="landing-nav">
				<a href="#inicio" aria-label="Global Conexit - ir al inicio"><img className="landing-logo" src={logo} alt="Global Conexit" /></a>
				<nav className="landing-links"><a href="#inicio">Inicio</a><a href="#planes">Planes</a><a href="#portal">Nosotros</a><a href="#soporte">Soporte</a></nav>
				<StarBorder className="portal-button" type="button" onClick={() => setShowClientLogin(true)} theme={theme} color="#ef7410" trailColor="#ffb84d" duration={5} thickness={1.4} radius={9} glow={0.45}>♟&nbsp; Mi Portal / Ingresar</StarBorder>
				<ThemeToggle theme={theme} onToggle={toggleTheme} />
			</header>

			<main>
				<section className="hero"><GridScan className="hero-grid-scan" lightMode={theme === "light"} linesColor={theme === "light" ? "#b9a58f" : "#7c7370"} scanColor={theme === "light" ? "#d96b20" : "#ffb84d"} cells={7} depth={2.2} depthFade={0.8} shading={0.45} reflection={0.16} points={false} scanDirection="pingpong" scanDuration={4.8} scanDelay={2.5} scanWidth={0.75} trail={0.38} glow={0.3} autoScan interactive={false} clickEffect="none" /><div className="hero-inner"><div className="hero-layout"><div className="hero-copy">
					<h1 ref={heroTitleRef}>
						<VariableProximity label="Navega a la" className="hero-title-proximity" containerRef={heroTitleRef} radius={130} falloff="gaussian" smoothing={0.16} fromFontVariationSettings="'wght' 800, 'opsz' 48" toFontVariationSettings="'wght' 1000, 'opsz' 72" />
						<br /><span className="accent"><VariableProximity label="velocidad" className="hero-title-proximity" containerRef={heroTitleRef} radius={130} falloff="gaussian" smoothing={0.16} fromFontVariationSettings="'wght' 800, 'opsz' 48" toFontVariationSettings="'wght' 1000, 'opsz' 72" /></span>
						<br /><VariableProximity label="de la" className="hero-title-proximity" containerRef={heroTitleRef} radius={130} falloff="gaussian" smoothing={0.16} fromFontVariationSettings="'wght' 800, 'opsz' 48" toFontVariationSettings="'wght' 1000, 'opsz' 72" />{" "}<span className="accent"><VariableProximity label="luz" className="hero-title-proximity" containerRef={heroTitleRef} radius={130} falloff="gaussian" smoothing={0.16} fromFontVariationSettings="'wght' 800, 'opsz' 48" toFontVariationSettings="'wght' 1000, 'opsz' 72" /></span>
					</h1>
					<p>Fibra óptica con estabilidad garantizada del <strong>99,9%</strong>, latencia ultra-baja y velocidades simétricas que transforman tu experiencia digital: hogar, oficina o gaming.</p>
					<div className="hero-stats"><div>{activeClientsState.status === "ready" ? <AnimatedStat value={activeClientsState.value} prefix="+" /> : <strong aria-label={activeClientsState.status === "loading" ? "Cargando clientes activos" : activeClientsState.error}>{activeClientsState.status === "loading" ? "..." : "—"}</strong>}<span>Clientes activos</span>{activeClientsState.status === "error" && <small className="hero-stat-error" role="status" title={activeClientsState.error}>No se pudo cargar el dato</small>}</div><div><AnimatedStat value={99.9} suffix="%" decimals={1} /><span>Navegación garantizada</span></div><div><AnimatedStat value={24} suffix="/7" /><span>Soporte técnico</span></div></div>
				</div><div className="hero-visual"><img src="/mini-erp/subfondo.jpeg" alt="Router de fibra óptica conectado a una red de alta velocidad" /></div></div></div></section>

				<section className="section" id="planes"><div className="section-heading"><span className="eyebrow">Planes de Internet</span><h2 className="section-title">Elige tu velocidad</h2><p className="section-subtitle">Fibra óptica simétrica, sin costos ocultos y sin letra pequeña.</p></div>
					<div className="plans">
						{plansState.status === "loading" && <p className="plans-message" role="status">Cargando planes...</p>}
						{plansState.status === "empty" && <p className="plans-message">En este momento no hay planes disponibles.</p>}
						{plansState.status === "error" && <div className="plans-message" role="alert"><p>{plansState.error}</p><StarBorder className="primary-button plans-retry" type="button" onClick={() => { setPlansState({ status: "loading", items: [], error: "" }); setPlansReload((attempt) => attempt + 1); }} theme={theme} color="#ef7410" trailColor="#ffb84d" duration={5} thickness={1.4} radius={8} glow={0.45}>Reintentar</StarBorder></div>}
						{plansState.items.map((plan) => <article className={`plan${plan.featured ? " featured" : ""}`} key={plan.id}>{plan.featured && <span className="popular">⚡ MÁS POPULAR</span>}<h3>{plan.name}</h3><div className="speed"><span>↓ {plan.down}</span><span>↑ {plan.up}</span></div><p className="price">{plan.price}<small>/mes</small></p><ul>{plan.features.map((feature) => <li key={feature}>{feature}</li>)}</ul><button className="primary-button" type="button" onClick={() => setSelectedPlan(plan)}>Cotizar ahora →</button></article>)}
					</div>
				</section>

				<section className="section diagnostic" ref={speedTestSectionRef}><div className="diagnostic-grid"><div><div className="meter"><span className="meter-label">VELOCIDAD DE DESCARGA</span><div className="gauge" style={{ "--gauge-progress": Math.min(gaugeValue / 700, 1) }}><svg viewBox="0 0 250 142" aria-hidden="true"><path className="gauge-track" pathLength="1" d="M 20 120 A 105 105 0 0 1 230 120" /><path className="gauge-progress" pathLength="1" d="M 20 120 A 105 105 0 0 1 230 120" /></svg><span className="gauge-needle" style={{ transform: `rotate(${gaugeAngle}deg)` }} /><span className="gauge-center" /><span className="gauge-value">{gaugeValue || 0}<br /><small>MBPS</small></span></div><div className="meter-stats"><div>↓ Descarga<strong>{speedTest.download || "—"} Mbps</strong></div><div>↑ Subida<strong>{speedTest.upload || "—"} Mbps</strong></div><div>Latencia<strong>{speedTest.latency || "—"} ms</strong></div></div><p className={`speed-status${speedTest.status === "error" ? " error" : ""}`}>{speedTest.error || (isTesting ? `Analizando tu conexión... ${speedTest.progress}%` : speedTest.status === "finished" ? "Medición completada con Cloudflare" : "El test se iniciará al llegar a esta sección")}</p></div><button className="primary-button" style={{ display:"flex", margin:"24px auto 0" }} type="button" onClick={() => startSpeedTest()} disabled={isTesting}>{isTesting ? "Midiendo conexión..." : speedTest.status === "finished" ? "↻ Repetir test" : "⚡ Test de velocidad"}</button></div><div className="diagnostic-copy"><span className="eyebrow">Diagnóstico en tiempo real</span><h2 className="section-title">¿Qué tan rápida<br /><span className="accent">es tu red</span> hoy?</h2><p className="section-subtitle">Con nuestra herramienta integrada mide tu velocidad de descarga, subida y latencia desde el portal, sin instalar nada.</p><div className="benefit"><span className="benefit-icon">🎮</span><div><strong>Gaming sin lag</strong><span>Latencia menor a 5 ms para una experiencia impecable.</span></div></div><div className="benefit"><span className="benefit-icon">📺</span><div><strong>Streaming en 4K</strong><span>Velocidad para múltiples streams en alta definición.</span></div></div><div className="benefit"><span className="benefit-icon">🏠</span><div><strong>Todos tus dispositivos</strong><span>Wi-Fi 6 para hasta 50 dispositivos sin perder rendimiento.</span></div></div></div></div></section>

				<section className="section portal-section" id="portal"><div className="section-heading"><span className="eyebrow">Portal de Clientes</span><h2 className="section-title">Gestiona tu servicio<br /><span className="accent">desde donde estés</span></h2><p className="section-subtitle">Control total de tu plan, facturas y soporte, en un solo lugar, disponible 24/7.</p></div><div className="portal-cards">{portalItems.map(([icon, title, text]) => <StarBorder className="portal-card" key={title} type="button" onClick={() => setShowClientLogin(true)} theme={theme} color="#ef7410" trailColor="#ffb84d" duration={6} thickness={1.4} radius={14} glow={0.4}><span className="portal-icon" aria-hidden="true">{icon}</span><span className="portal-card-title">{title}</span><span className="portal-card-copy">{text}</span></StarBorder>)}</div></section>
			</main>

			<footer className="footer" id="soporte">
				<div className="footer-grid">
					<div>
						<a href="#inicio" aria-label="Volver al inicio"><img className="footer-logo" src={logo} alt="Global Conexit" /></a>
						<p>Conectando vidas con fibra óptica de última generación. Velocidad, estabilidad y confianza en cada megabyte.</p>
					</div>
					<div>
						<h3>Servicios</h3>
						<a href="#planes">Planes de Internet</a>
						<a href="https://wa.me/573249476733?text=Hola%2C%20quiero%20informaci%C3%B3n%20sobre%20Internet%20Empresarial" target="_blank" rel="noreferrer">Internet Empresarial</a>
						<a href="https://wa.me/573249476733?text=Hola%2C%20necesito%20soporte%20t%C3%A9cnico" target="_blank" rel="noreferrer">Soporte Técnico</a>
					</div>
					<div>
						<h3>Empresa</h3>
						<a href="#portal" aria-label="Ir a la sección del portal de clientes">Quiénes somos</a>
						<button type="button" aria-label="Ver información de nuestro equipo" onClick={() => showInfoAlert("Nuestro equipo", "El equipo de Global Conexit trabaja para brindarte una conexión estable y atención cercana.")}>Nuestro equipo</button>
						<a href="mailto:soporte@globalconexit.com?subject=Solicitud%20de%20trabajo">Trabaja con nosotros</a>
						<button type="button" aria-label="Ver noticias de Global Conexit" onClick={() => showInfoAlert("Noticias", "Pronto compartiremos novedades, mejoras de cobertura y comunicados importantes.")}>Noticias</button>
					</div>
					<div>
						<h3>Contacto</h3>
						<p><a href="tel:+573059157061">☎ +57 305-915-7061</a>Atención 8:00 a.m - 5:00 p.m</p>
						<p><a href="mailto:soporte@globalconexit.com">✉ soporte@globalconexit.com</a>Soporte técnico</p>
						<p><a href="https://maps.google.com/?q=Cra.%2015%20%2393-75%2C%20Argelia%20Ant" target="_blank" rel="noreferrer">⌖ Cra. 15 #93-75, Argelia Ant</a></p>
					</div>
				</div>
				<div className="footer-bottom">
					<span>© 2026 Global Conexit S.A.S. NIT 900.123.456-7. Todos los derechos reservados.</span>
					<span>
						<button type="button" aria-label="Leer política de privacidad" onClick={() => showInfoAlert("Política de privacidad", "Tus datos se usan únicamente para gestionar solicitudes, contratos y atención al cliente.")}>Política de privacidad</button>
						{" - "}
						<button type="button" aria-label="Leer términos de uso" onClick={() => showInfoAlert("Términos de uso", "El uso del portal implica el cumplimiento de las condiciones del servicio contratado.")}>Términos de uso</button>
						{" - "}
						<button type="button" aria-label="Leer información de cookies" onClick={() => showInfoAlert("Cookies", "Este sitio utiliza tecnologías básicas para recordar preferencias y mejorar tu experiencia.")}>Cookies</button>
					</span>
				</div>
			</footer>
			<nav className="landing-bottom-nav" aria-label="Navegación principal">
				<a href="#inicio"><i className="bi bi-house-door-fill" aria-hidden="true" /><span>Inicio</span></a>
				<a href="#planes"><i className="bi bi-wifi" aria-hidden="true" /><span>Planes</span></a>
				<a href="#portal"><i className="bi bi-people-fill" aria-hidden="true" /><span>Nosotros</span></a>
				<a href="#soporte"><i className="bi bi-headset" aria-hidden="true" /><span>Soporte</span></a>
			</nav>
			<StarBorder as="a" className="whatsapp" href="https://wa.me/573249476733?text=Hola%2C%20necesito%20informaci%C3%B3n%20sobre%20los%20servicios%20de%20Global%20Conexit" aria-label="Contactar por WhatsApp" title="Abrir chat de WhatsApp" target="_blank" rel="noreferrer" theme={theme} color="#eafff1" trailColor="#ffffff" duration={6} thickness={1.2} radius={12} glow={0.45}>
				<svg viewBox="0 0 448 512" aria-hidden="true" focusable="false">
					<path fill="currentColor" d="M380.9 97.1C339 55.1 283.2 32 223.9 32 101.5 32 1.9 131.5 1.9 254c0 39.1 10.2 77.3 29.6 111L0 480l117.7-30.9c32.4 17.7 68.9 27 106.1 27h.1c122.4 0 222-99.6 222-222 0-59.3-23.1-115.1-65-157zm-157 341.6c-33.2 0-65.7-8.9-94-25.7l-6.7-4-69.8 18.3L72 359.2l-4.4-7c-18.5-29.4-28.2-63.4-28.2-98.3 0-101.7 82.8-184.5 184.6-184.5 49.3 0 95.6 19.2 130.4 54.1 34.8 34.9 56.2 81.2 56.1 130.5 0 101.8-84.1 184.7-186.6 184.7zm101.2-138.2c-5.5-2.8-32.8-16.2-37.9-18s-8.8-2.8-12.5 2.8-14.3 18-17.6 21.7-6.5 4.2-12 1.4c-32.7-16.3-54.1-29.1-75.5-65.9-5.7-9.8 5.7-9.1 16.3-30.4 1.8-3.7.9-6.9-.5-9.7s-12.5-30.1-17.1-41.2c-4.5-10.8-9.1-9.3-12.5-9.5-3.2-.2-6.9-.2-10.6-.2s-9.7 1.4-14.8 6.9c-5.1 5.6-19.4 19-19.4 46.3s19.9 53.7 22.6 57.4c2.8 3.7 39.1 59.7 94.8 83.8 35.2 15.2 49 16.5 66.6 13.9 10.7-1.6 32.8-13.4 37.4-26.4 4.6-13 4.6-24.1 3.2-26.4s-5.1-3.7-10.6-6.5z"/>
				</svg>
			</StarBorder>
			<StarBorder as="a" className="admin-access admin-access-desktop" href="/mini-erp/admin" aria-label="Acceso administrativo" title="Acceso administrativo" theme={theme} color="#ef7410" trailColor="#ffb84d" duration={6} thickness={1.2} radius={8} glow={0.4}><i className="bi bi-shield-lock-fill" aria-hidden="true" /><span>Acceso administrativo</span></StarBorder>
			<StarBorder as="a" className="admin-access admin-access-mobile" href="/mini-erp/admin" aria-label="Acceso administrativo" title="Acceso administrativo" theme={theme} color="#ef7410" trailColor="#ffb84d" duration={6} thickness={1.2} radius={22} glow={0.4}><i className="bi bi-shield-lock-fill" aria-hidden="true" /><span className="visually-hidden">Acceso administrativo</span></StarBorder>
		</div>
	);
}

export default Home;
