<!DOCTYPE html>
<html lang="km">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>កម្មវិធីរើសសិស្សសំណាង - វិទ្យាល័យព្រះនរោត្តម សីហមុនី</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Kantumruy+Pro:wght@300;400;700&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/canvas-confetti@1.6.0/dist/confetti.browser.min.js"></script>
    <style>
        :root { --accent: #8b5cf6; }
        body { 
            font-family: 'Kantumruy Pro', sans-serif; 
            background: #020617; color: white; min-height: 100vh; overflow-x: hidden;
            background-image: radial-gradient(circle at 50% 0%, rgba(139, 92, 246, 0.1) 0%, transparent 50%);
        }

        .glass { background: rgba(15, 23, 42, 0.6); backdrop-filter: blur(12px); border: 1px solid rgba(255, 255, 255, 0.08); box-shadow: 0 8px 32px rgba(0,0,0,0.3); }
        .gold-text { background: linear-gradient(to bottom, #fff3b0, #f59e0b, #b45309); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
        
        .spinning { animation: pulse 0.15s infinite; filter: drop-shadow(0 0 15px var(--accent)); }
        @keyframes pulse { 0%, 100% { transform: scale(1); } 50% { transform: scale(1.05); } }

        #particles { position: fixed; top: 0; left: 0; width: 100%; height: 100%; z-index: -1; pointer-events: none; }
        
        .active-class { background: linear-gradient(135deg, #8b5cf6, #d946ef) !important; border: none !important; transform: translateY(-2px); box-shadow: 0 4px 12px rgba(139, 92, 246, 0.4); }
        
        .logo-glow {
            filter: drop-shadow(0 0 15px rgba(245, 158, 11, 0.3));
            transition: 0.3s ease;
        }
        .custom-scroll::-webkit-scrollbar { width: 4px; }
        .custom-scroll::-webkit-scrollbar-thumb { background: rgba(255,255,255,0.1); border-radius: 10px; }
    </style>
</head>
<body class="p-2 md:p-6">
    <canvas id="particles"></canvas>

    <!-- Motto Section (Top Center) -->
    <div class="w-full text-center mb-6 pt-2">
        <h2 class="gold-text text-lg md:text-2xl font-bold tracking-[0.3em] uppercase">ព្រះរាជាណាចក្រកម្ពុជា</h2>
        <h2 class="gold-text text-sm md:text-lg font-bold tracking-[0.1em] mt-1">ជាតិ សាសនា ព្រះមហាក្សត្រ</h2>
        <div class="h-[1.5px] w-32 bg-gradient-to-r from-transparent via-amber-500 to-transparent mx-auto mt-2"></div>
    </div>

    <!-- Main Header -->
    <header class="w-full max-w-7xl mx-auto mb-10">
        <div class="flex items-center justify-between gap-4 px-4">
            <!-- Left Info -->
            <div class="flex-1 hidden md:block">
                <div id="clock" class="text-sm font-bold tracking-[0.2em] text-slate-500 bg-white/5 px-4 py-1 rounded-full border border-white/5 inline-block">00:00:00</div>
            </div>

            <!-- Center Title -->
            <div class="flex-[2] text-center">
                <h1 class="gold-text text-3xl md:text-5xl lg:text-7xl font-black filter drop-shadow-lg leading-tight">
                    វិទ្យាល័យព្រះនរោត្តម សីហមុនី
                </h1>
            </div>

            <!-- Right Logo -->
            <div class="flex-1 flex justify-end">
                <div class="relative group cursor-pointer" onclick="document.getElementById('logoInput').click()">
                    <div class="absolute inset-0 bg-amber-500/10 blur-2xl rounded-full"></div>
                    <img id="schoolLogo" src="https://via.placeholder.com/150?text=Logo" 
                         class="logo-glow w-24 h-24 md:w-36 md:h-36 rounded-full border-2 border-amber-500/20 object-cover relative z-10 shadow-2xl">
                    <div class="absolute inset-0 z-20 flex items-center justify-center opacity-0 group-hover:opacity-100 transition-opacity">
                        <span class="bg-black/60 px-3 py-1 rounded-full text-[10px] text-white">ប្តូរ Logo</span>
                    </div>
                    <input type="file" id="logoInput" class="hidden" accept="image/*" onchange="uploadLogo(this)">
                </div>
            </div>
        </div>
    </header>

    <!-- Main Layout -->
    <main class="w-full max-w-7xl mx-auto grid grid-cols-1 lg:grid-cols-12 gap-6">
        <!-- Left: Control Panel -->
        <div class="lg:col-span-3 space-y-4">
            <div class="glass p-5 rounded-[2rem]">
                <h3 class="text-fuchsia-400 text-[10px] font-bold uppercase mb-4 flex items-center gap-2">📂 ជ្រើសរើសថ្នាក់</h3>
                <div id="classGrid" class="grid grid-cols-3 lg:grid-cols-2 gap-2"></div>
            </div>

            <div class="glass p-5 rounded-[2rem] border-l-4 border-l-emerald-500">
                <h3 class="text-emerald-400 text-[10px] font-bold uppercase mb-4">⚡ ចែកក្រុមរហ័ស</h3>
                <div class="flex gap-2">
                    <input type="number" id="groupCount" value="4" class="w-full bg-slate-900 border border-slate-700 rounded-xl p-2 text-xs text-center text-white outline-none">
                    <button onclick="generateGroups()" class="bg-emerald-600 hover:bg-emerald-500 px-4 py-2 rounded-xl text-[10px] font-bold transition-all">ចែក</button>
                </div>
            </div>
        </div>

        <!-- Center: Spin Area -->
        <div class="lg:col-span-6 space-y-4">
            <div class="glass p-10 rounded-[2.5rem] flex flex-col items-center justify-center relative overflow-hidden min-h-[380px]">
                <p id="activeClassLabel" class="text-[10px] text-slate-500 font-bold uppercase mb-6 tracking-[0.3em]">រង់ចាំ...</p>
                <div id="displayArea" class="text-4xl md:text-7xl font-black text-white text-center mb-10 min-h-[140px] flex items-center drop-shadow-2xl">ត្រៀមខ្លួន?</div>
                <button onclick="pickWinner()" id="spinBtn" class="w-full max-w-sm py-5 rounded-2xl bg-gradient-to-r from-violet-600 to-fuchsia-600 text-xl font-bold shadow-xl shadow-violet-900/20 active:scale-95 transition-all">
                    🎰 ចាប់រើសឈ្មោះសំណាង
                </button>
            </div>
            <div class="glass p-4 rounded-2xl min-h-[60px] flex items-center justify-center">
                <div id="history" class="flex flex-wrap justify-center gap-2 text-slate-500 text-[10px] uppercase font-bold tracking-widest">ប្រវត្តិអ្នកសំណាង</div>
            </div>
        </div>

        <!-- Right: Name Management -->
        <div class="lg:col-span-3">
            <div class="glass p-5 rounded-[2rem] h-full flex flex-col">
                <div class="flex justify-between items-center mb-4">
                    <h3 class="text-amber-400 text-[10px] font-bold uppercase">📋 បញ្ជីឈ្មោះ</h3>
                    <span class="text-[10px] bg-white/5 px-2 py-1 rounded text-slate-400">សរុប: <b id="countAll" class="text-white">0</b></span>
                </div>
                <textarea id="nameInput" oninput="saveData()" class="flex-grow w-full bg-slate-900/30 border border-white/5 rounded-2xl p-4 text-xs text-slate-300 outline-none h-[400px] resize-none custom-scroll" placeholder="បញ្ចូលឈ្មោះសិស្ស..."></textarea>
            </div>
        </div>
    </main>

    <!-- Modal: Group Result -->
    <div id="groupArea" class="hidden fixed inset-0 z-50 bg-black/90 backdrop-blur-xl p-6 flex items-center justify-center">
        <div class="glass w-full max-w-6xl p-8 rounded-[3rem] max-h-[85vh] overflow-y-auto custom-scroll">
            <div class="flex justify-between items-center mb-8">
                <h3 class="gold-text text-2xl font-bold uppercase">លទ្ធផលនៃការបែងចែកក្រុម</h3>
                <button onclick="document.getElementById('groupArea').classList.add('hidden')" class="text-slate-400 hover:text-white text-3xl">✕</button>
            </div>
            <div id="groupGrid" class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6"></div>
        </div>
    </div>

    <script>
        const classList = ["7A", "7B", "7C", "8A", "8B", "9A", "9B", "10A", "11A", "12A", "12B", "12C"];
        let currentClass = "7A";
        let db = JSON.parse(localStorage.getItem('norodom_premium_db')) || {};

        function updateClock() {
            const now = new Date();
            const clock = document.getElementById('clock');
            if(clock) clock.innerText = now.toLocaleTimeString('en-GB');
        }
        setInterval(updateClock, 1000); updateClock();

        const canvas = document.getElementById('particles');
        const ctx = canvas.getContext('2d');
        let particles = [];
        function initParticles() {
            canvas.width = window.innerWidth; canvas.height = window.innerHeight;
            particles = [];
            for(let i=0; i<50; i++) particles.push({ x: Math.random()*canvas.width, y: Math.random()*canvas.height, speedY: Math.random()*0.3+0.1, size: Math.random()*2 });
        }
        function drawParticles() {
            ctx.clearRect(0,0,canvas.width, canvas.height);
            ctx.fillStyle = "rgba(255,255,255,0.2)";
            particles.forEach(p => {
                ctx.beginPath(); ctx.arc(p.x, p.y, p.size, 0, Math.PI*2); ctx.fill();
                p.y -= p.speedY; if(p.y < 0) p.y = canvas.height;
            });
            requestAnimationFrame(drawParticles);
        }
        window.addEventListener('resize', initParticles); initParticles(); drawParticles();

        function uploadLogo(input) {
            if (input.files && input.files[0]) {
                const reader = new FileReader();
                reader.onload = e => {
                    document.getElementById('schoolLogo').src = e.target.result;
                    localStorage.setItem('norodom_logo_v1', e.target.result);
                };
                reader.readAsDataURL(input.files[0]);
            }
        }

        window.onload = () => {
            const savedLogo = localStorage.getItem('norodom_logo_v1');
            if (savedLogo) document.getElementById('schoolLogo').src = savedLogo;
            const grid = document.getElementById('classGrid');
            classList.forEach(cls => {
                const btn = document.createElement('button');
                btn.innerText = cls; btn.id = `btn-${cls}`;
                btn.className = "py-3 text-xs font-bold glass rounded-xl transition-all border border-white/5";
                btn.onclick = () => selectClass(cls);
                grid.appendChild(btn);
            });
            selectClass("7A");
        };

        function selectClass(cls) {
            currentClass = cls;
            document.querySelectorAll('#classGrid button').forEach(b => b.classList.remove('active-class'));
            document.getElementById(`btn-${cls}`).classList.add('active-class');
            document.getElementById('activeClassLabel').innerText = "ថ្នាក់ទី " + cls;
            document.getElementById('nameInput').value = db[cls] || "";
            document.getElementById('displayArea').innerText = "ត្រៀមខ្លួន?";
            updateCount();
        }

        function saveData() {
            db[currentClass] = document.getElementById('nameInput').value;
            localStorage.setItem('norodom_premium_db', JSON.stringify(db));
            updateCount();
        }

        function getNames() { return document.getElementById('nameInput').value.split(/[\n,]+/).map(n => n.trim()).filter(n => n !== ""); }
        function updateCount() { document.getElementById('countAll').innerText = getNames().length; }

        function pickWinner() {
            const names = getNames();
            if (names.length === 0) return alert("សូមបញ្ចូលឈ្មោះសិស្ស!");
            const btn = document.getElementById('spinBtn');
            const display = document.getElementById('displayArea');
            btn.disabled = true; display.classList.add('spinning');
            let count = 0;
            const timer = setInterval(() => {
                display.innerText = names[Math.floor(Math.random()*names.length)];
                if(++count > 30) {
                    clearInterval(timer);
                    const winner = names[Math.floor(Math.random()*names.length)];
                    display.innerText = winner; display.classList.remove('spinning');
                    confetti({ particleCount: 150, spread: 80, origin: { y: 0.6 } });
                    const h = document.createElement('div');
                    h.className = "bg-violet-600/20 border border-violet-500/30 px-3 py-1 rounded-full text-[10px] text-violet-300 animate-bounce";
                    h.innerText = "🏆 " + winner;
                    const hist = document.getElementById('history');
                    if(hist.innerText.includes("ប្រវត្តិ")) hist.innerHTML = "";
                    hist.prepend(h);
                    btn.disabled = false;
                }
            }, 60);
        }

        function generateGroups() {
            const names = getNames();
            const num = parseInt(document.getElementById('groupCount').value);
            if(names.length < num) return alert("សិស្សតិចពេក!");
            const shuffled = [...names].sort(() => Math.random() - 0.5);
            const groups = Array.from({length: num}, () => []);
            shuffled.forEach((n, i) => groups[i % num].push(n));
            const grid = document.getElementById('groupGrid');
            grid.innerHTML = "";
            groups.forEach((g, i) => {
                grid.innerHTML += `
                    <div class="glass p-6 rounded-[2.5rem] border-t-4 border-t-fuchsia-500/50">
                        <p class="text-fuchsia-400 font-bold text-sm mb-4 uppercase tracking-widest">ក្រុមទី ${i+1}</p>
                        <div class="space-y-2 text-xs text-slate-300">${g.map((name, idx) => `<div class="flex gap-2"><span class="text-slate-500">${idx+1}.</span> ${name}</div>`).join('')}</div>
                    </div>`;
            });
            document.getElementById('groupArea').classList.remove('hidden');
        }
    </script>
</body>
</html>
Model 1:23 PM
ThinkingThoughts
Expand to view model thoughts

chevron_right
