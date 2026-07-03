/* ── HoopDB Frontend ─────────────────────────────────────────── */

const API = '';   // same-origin — Javalin serves static files

// ── DOM refs ─────────────────────────────────────────────────────
const pageTitle    = document.getElementById('page-title');
const pageSubtitle = document.getElementById('page-subtitle');
const pageContent  = document.getElementById('page-content');
const topbarActions= document.getElementById('topbar-actions');
const modal        = document.getElementById('modal');
const modalTitle   = document.getElementById('modal-title');
const modalFields  = document.getElementById('modal-fields');
const modalForm    = document.getElementById('modal-form');
const modalClose   = document.getElementById('modal-close');
const modalCancel  = document.getElementById('modal-cancel');
const toast        = document.getElementById('toast');

// ── Toast ─────────────────────────────────────────────────────────
function showToast(msg, type = 'success') {
    toast.textContent = msg;
    toast.className = `toast ${type} show`;
    setTimeout(() => toast.classList.remove('show'), 3500);
}

// ── Modal ─────────────────────────────────────────────────────────
function openModal(title, fieldsHtml, onSubmit) {
    modalTitle.textContent = title;
    modalFields.innerHTML = fieldsHtml;
    modal.classList.add('open');
    modalForm.onsubmit = async (e) => {
        e.preventDefault();
        await onSubmit();
    };
    // Focus first input
    setTimeout(() => modalFields.querySelector('input,select')?.focus(), 50);
}
function closeModal() { modal.classList.remove('open'); }
modalClose.onclick  = closeModal;
modalCancel.onclick = closeModal;
modal.addEventListener('click', e => { if (e.target === modal) closeModal(); });

// ── API helpers ───────────────────────────────────────────────────
async function apiFetch(url, opts = {}) {
    const res = await fetch(API + url, {
        headers: { 'Content-Type': 'application/json' },
        ...opts
    });
    const text = await res.text();
    let data;
    try { data = JSON.parse(text); } catch { data = text; }
    if (!res.ok) throw new Error(data?.error || data || `HTTP ${res.status}`);
    return data;
}

// ── Router ────────────────────────────────────────────────────────
document.querySelectorAll('.nav-item').forEach(link => {
    link.addEventListener('click', e => {
        e.preventDefault();
        document.querySelectorAll('.nav-item').forEach(l => l.classList.remove('active'));
        link.classList.add('active');
        loadView(link.dataset.view);
    });
});

function setPage(title, subtitle) {
    pageTitle.textContent   = title;
    pageSubtitle.textContent = subtitle;
    topbarActions.innerHTML = '';
}

function loading() {
    pageContent.innerHTML = '<div class="spinner-wrap"><i class="fa-solid fa-spinner fa-spin fa-2x"></i></div>';
}

// ── VIEWS ─────────────────────────────────────────────────────────

async function loadView(view) {
    loading();
    try {
        switch (view) {
            case 'dashboard':  await viewDashboard();  break;
            case 'players':    await viewPlayers();    break;
            case 'teams':      await viewTeams();      break;
            case 'coaches':    await viewCoaches();    break;
            case 'matches':    await viewMatches();    break;
            case 'standings':  await viewStandings();  break;
            case 'reports':    await viewReports();    break;
            default:           await viewDashboard();
        }
    } catch (e) {
        pageContent.innerHTML = `<div class="empty-state"><i class="fa-solid fa-triangle-exclamation"></i><p style="color:var(--red)">${e.message}</p></div>`;
    }
}

/* ─── DASHBOARD ──────────────────────────────────────────────── */
async function viewDashboard() {
    setPage('Dashboard', 'League overview');

    const [stats, wins, avgs] = await Promise.all([
        apiFetch('/api/dashboard'),
        apiFetch('/api/reports/team-wins'),
        apiFetch('/api/reports/career-avgs')
    ]);

    const cards = [
        { label: 'Players',    value: stats.totalPlayers,  icon: 'fa-person-running' },
        { label: 'Teams',      value: stats.totalTeams,    icon: 'fa-shield-halved'  },
        { label: 'Matches',    value: stats.totalMatches,  icon: 'fa-whistle'         },
        { label: 'Venues',     value: stats.totalVenues,   icon: 'fa-building'        },
        { label: 'Coaches',    value: stats.totalCoaches,  icon: 'fa-user-tie'        },
        { label: 'Champion',   value: stats.lastChampion || '—', icon: 'fa-trophy'  },
    ];

    const topWins = wins.slice(0, 5);
    const topAvgs = avgs.slice(0, 10);

    pageContent.innerHTML = `
    <div class="fade-in">
        <div class="stat-grid">
            ${cards.map(c => `
            <div class="stat-card">
                <div class="stat-card-label">${c.label}</div>
                <div class="stat-card-value">${c.value}</div>
                <i class="fa-solid ${c.icon} stat-card-icon"></i>
            </div>`).join('')}
        </div>

        <div style="display:grid;grid-template-columns:1fr 1fr;gap:20px;flex-wrap:wrap">

            <div class="section-card">
                <div class="section-card-header">
                    <div class="section-card-title"><i class="fa-solid fa-trophy"></i> Top 5 Teams (All-Time Wins)</div>
                </div>
                <table>
                    <thead><tr><th>#</th><th>Team</th><th>W</th><th>L</th></tr></thead>
                    <tbody>
                    ${topWins.map((r, i) => `
                        <tr>
                            <td><span class="rank-num ${i===0?'gold':i===1?'silver':i===2?'bronze':''}">${i+1}</span></td>
                            <td><span class="player-name">${r.team}</span><br><small style="color:var(--text-muted)">${r.city||''}</small></td>
                            <td style="color:var(--green);font-weight:700">${r.totalWins}</td>
                            <td style="color:var(--red)">${r.totalLosses}</td>
                        </tr>`).join('')}
                    </tbody>
                </table>
            </div>

            <div class="section-card">
                <div class="section-card-header">
                    <div class="section-card-title"><i class="fa-solid fa-chart-bar"></i> Top Scorers (Career Avg)</div>
                </div>
                <table>
                    <thead><tr><th>#</th><th>Player</th><th>GP</th><th>PPG</th><th>APG</th><th>RPG</th></tr></thead>
                    <tbody>
                    ${topAvgs.map((r, i) => `
                        <tr>
                            <td><span class="rank-num ${i===0?'gold':i===1?'silver':i===2?'bronze':''}">${i+1}</span></td>
                            <td class="player-name">${r.player}</td>
                            <td style="color:var(--text-muted)">${r.games}</td>
                            <td style="color:var(--primary);font-weight:700">${r.avgPts}</td>
                            <td>${r.avgAst}</td>
                            <td>${r.avgReb}</td>
                        </tr>`).join('')}
                    </tbody>
                </table>
            </div>

        </div>
    </div>`;
}

/* ─── PLAYERS ────────────────────────────────────────────────── */
async function viewPlayers() {
    setPage('Players', 'Manage player database');
    topbarActions.innerHTML = `<button class="btn-primary" id="btn-add-player"><i class="fa-solid fa-plus"></i> Add Player</button>`;
    document.getElementById('btn-add-player').onclick = () => openAddPlayer();

    const players = await apiFetch('/api/players');
    renderPlayerTable(players);
}

function renderPlayerTable(players) {
    if (!players.length) {
        pageContent.innerHTML = `<div class="empty-state"><i class="fa-solid fa-person-running"></i><p>No players found</p></div>`;
        return;
    }
    pageContent.innerHTML = `
    <div class="section-card fade-in">
        <div class="table-toolbar">
            <div class="search-bar">
                <i class="fa-solid fa-magnifying-glass"></i>
                <input type="text" id="player-search" placeholder="Search players…">
            </div>
            <span style="font-size:13px;color:var(--text-muted)">${players.length} players</span>
        </div>
        <div class="table-wrap">
        <table id="player-table">
            <thead><tr>
                <th>ID</th><th>Name</th><th>Position</th>
                <th>Height (cm)</th><th>Weight (kg)</th><th>Team</th><th>Actions</th>
            </tr></thead>
            <tbody>
            ${players.map(p => `
            <tr data-id="${p.playerId}">
                <td style="color:var(--text-muted)">${p.playerId}</td>
                <td class="player-name">${p.playerName}</td>
                <td><span class="pos-badge">${p.position || '—'}</span></td>
                <td>${p.height || '—'}</td>
                <td>${p.weight || '—'}</td>
                <td>${p.teamName ? `<span class="team-pill">${p.teamName}</span>` : '<span style="color:var(--text-muted)">—</span>'}</td>
                <td><div class="td-actions">
                    <button class="btn-icon danger" title="Delete" onclick="deletePlayer(${p.playerId})">
                        <i class="fa-solid fa-trash"></i>
                    </button>
                </div></td>
            </tr>`).join('')}
            </tbody>
        </table>
        </div>
    </div>`;

    // Live search
    let allPlayers = players;
    const searchInput = document.getElementById('player-search');
    let searchTimer;
    searchInput.addEventListener('input', () => {
        clearTimeout(searchTimer);
        const q = searchInput.value.trim();
        if (!q) { renderRows(allPlayers); return; }
        searchTimer = setTimeout(async () => {
            try {
                const results = await apiFetch(`/api/players?search=${encodeURIComponent(q)}`);
                renderRows(results);
            } catch {}
        }, 300);
    });

    function renderRows(data) {
        const tbody = document.querySelector('#player-table tbody');
        tbody.innerHTML = data.map(p => `
            <tr>
                <td style="color:var(--text-muted)">${p.playerId}</td>
                <td class="player-name">${p.playerName}</td>
                <td><span class="pos-badge">${p.position || '—'}</span></td>
                <td>${p.height || '—'}</td>
                <td>${p.weight || '—'}</td>
                <td>${p.teamName ? `<span class="team-pill">${p.teamName}</span>` : '<span style="color:var(--text-muted)">—</span>'}</td>
                <td><div class="td-actions">
                    <button class="btn-icon danger" title="Delete" onclick="deletePlayer(${p.playerId})">
                        <i class="fa-solid fa-trash"></i>
                    </button>
                </div></td>
            </tr>`).join('');
    }
}

function openAddPlayer() {
    openModal('Add Player', `
        <div class="form-group"><label>FULL NAME</label><input type="text" id="f-name" placeholder="e.g. LeBron James" required></div>
        <div class="form-group"><label>POSITION</label>
            <select id="f-pos">
                <option value="G">Guard (G)</option>
                <option value="F">Forward (F)</option>
                <option value="C">Center (C)</option>
                <option value="Bench">Bench</option>
            </select>
        </div>
        <div class="form-group"><label>HEIGHT (cm)</label><input type="number" step="0.1" id="f-height" placeholder="e.g. 206.0"></div>
        <div class="form-group"><label>WEIGHT (kg)</label><input type="number" step="0.1" id="f-weight" placeholder="e.g. 113.0"></div>
    `, async () => {
        try {
            const res = await apiFetch('/api/players', {
                method: 'POST',
                body: JSON.stringify({
                    playerName: document.getElementById('f-name').value,
                    position:   document.getElementById('f-pos').value,
                    height:     parseFloat(document.getElementById('f-height').value || 0),
                    weight:     parseFloat(document.getElementById('f-weight').value || 0),
                })
            });
            closeModal();
            showToast(`Player added (ID: ${res.playerId})`);
            await viewPlayers();
        } catch(e) { showToast(e.message, 'error'); }
    });
}

window.deletePlayer = async (id) => {
    if (!confirm(`Delete player #${id}? This also removes their performance records.`)) return;
    try {
        await apiFetch(`/api/players/${id}`, { method: 'DELETE' });
        showToast('Player deleted');
        await viewPlayers();
    } catch(e) { showToast(e.message, 'error'); }
};

/* ─── TEAMS ──────────────────────────────────────────────────── */
async function viewTeams() {
    setPage('Teams', 'Manage organization teams');
    topbarActions.innerHTML = `<button class="btn-primary" id="btn-add-team"><i class="fa-solid fa-plus"></i> Add Team</button>`;
    document.getElementById('btn-add-team').onclick = () => openAddTeam();

    const teams = await apiFetch('/api/teams');
    if (!teams.length) {
        pageContent.innerHTML = `<div class="empty-state"><i class="fa-solid fa-shield-halved"></i><p>No teams found</p></div>`;
        return;
    }
    pageContent.innerHTML = `
    <div class="section-card fade-in">
        <div class="table-toolbar">
            <span style="font-size:13px;color:var(--text-muted)">${teams.length} teams</span>
        </div>
        <div class="table-wrap">
        <table>
            <thead><tr><th>ID</th><th>Team Name</th><th>City</th><th>Coach ID</th><th>Founded</th></tr></thead>
            <tbody>
            ${teams.map(t => `
            <tr>
                <td style="color:var(--text-muted)">${t.teamId}</td>
                <td class="player-name">${t.teamName}</td>
                <td>${t.city || '—'}</td>
                <td>${t.coachId || '—'}</td>
                <td style="color:var(--text-muted)">${t.startDate || '—'}</td>
            </tr>`).join('')}
            </tbody>
        </table>
        </div>
    </div>`;
}

function openAddTeam() {
    openModal('Add Team', `
        <div class="form-group"><label>TEAM NAME</label><input type="text" id="f-name" placeholder="e.g. Chicago Bulls" required></div>
        <div class="form-group"><label>CITY</label><input type="text" id="f-city" placeholder="e.g. Chicago"></div>
        <div class="form-group"><label>COACH ID</label><input type="number" id="f-coach" placeholder="Coach ID from Coaches tab" required></div>
    `, async () => {
        try {
            const res = await apiFetch('/api/teams', {
                method: 'POST',
                body: JSON.stringify({
                    teamName: document.getElementById('f-name').value,
                    city:     document.getElementById('f-city').value,
                    coachId:  parseInt(document.getElementById('f-coach').value),
                })
            });
            closeModal();
            showToast(`Team added (ID: ${res.teamId})`);
            await viewTeams();
        } catch(e) { showToast(e.message, 'error'); }
    });
}

/* ─── COACHES ────────────────────────────────────────────────── */
async function viewCoaches() {
    setPage('Coaches', 'League coaching staff');
    topbarActions.innerHTML = `<button class="btn-primary" id="btn-add-coach"><i class="fa-solid fa-plus"></i> Add Coach</button>`;
    document.getElementById('btn-add-coach').onclick = () => openAddCoach();

    const coaches = await apiFetch('/api/coaches');
    if (!coaches.length) {
        pageContent.innerHTML = `<div class="empty-state"><i class="fa-solid fa-user-tie"></i><p>No coaches found</p></div>`;
        return;
    }
    pageContent.innerHTML = `
    <div class="section-card fade-in">
        <div class="table-toolbar">
            <span style="font-size:13px;color:var(--text-muted)">${coaches.length} coaches</span>
        </div>
        <div class="table-wrap">
        <table>
            <thead><tr><th>ID</th><th>Name</th><th>Experience (yrs)</th><th>Actions</th></tr></thead>
            <tbody>
            ${coaches.map(c => `
            <tr>
                <td style="color:var(--text-muted)">${c.coachId}</td>
                <td class="player-name">${c.coachName}</td>
                <td>
                    <div style="display:flex;align-items:center;gap:8px">
                        <div style="width:${Math.min(c.experience * 4, 100)}px;height:6px;background:var(--primary);border-radius:4px;opacity:.7"></div>
                        ${c.experience}
                    </div>
                </td>
                <td><div class="td-actions">
                    <button class="btn-icon" title="Edit" onclick="editCoach(${c.coachId},'${c.coachName.replace(/'/g,"\\'")}',${c.experience})">
                        <i class="fa-solid fa-pen"></i>
                    </button>
                    <button class="btn-icon danger" title="Delete" onclick="deleteCoach(${c.coachId})">
                        <i class="fa-solid fa-trash"></i>
                    </button>
                </div></td>
            </tr>`).join('')}
            </tbody>
        </table>
        </div>
    </div>`;
}

function openAddCoach() {
    openModal('Add Coach', `
        <div class="form-group"><label>FULL NAME</label><input type="text" id="f-name" placeholder="Coach name" required></div>
        <div class="form-group"><label>EXPERIENCE (years)</label><input type="number" id="f-exp" placeholder="e.g. 12" min="0" required></div>
    `, async () => {
        try {
            const res = await apiFetch('/api/coaches', {
                method: 'POST',
                body: JSON.stringify({
                    coachName:  document.getElementById('f-name').value,
                    experience: parseInt(document.getElementById('f-exp').value),
                })
            });
            closeModal();
            showToast(`Coach added (ID: ${res.coachId})`);
            await viewCoaches();
        } catch(e) { showToast(e.message, 'error'); }
    });
}

window.editCoach = (id, name, exp) => {
    openModal('Edit Coach', `
        <div class="form-group"><label>FULL NAME</label><input type="text" id="f-name" value="${name}" required></div>
        <div class="form-group"><label>EXPERIENCE (years)</label><input type="number" id="f-exp" value="${exp}" min="0" required></div>
    `, async () => {
        try {
            await apiFetch(`/api/coaches/${id}`, {
                method: 'PUT',
                body: JSON.stringify({
                    coachName:  document.getElementById('f-name').value,
                    experience: parseInt(document.getElementById('f-exp').value),
                })
            });
            closeModal();
            showToast('Coach updated');
            await viewCoaches();
        } catch(e) { showToast(e.message, 'error'); }
    });
};

window.deleteCoach = async (id) => {
    if (!confirm(`Delete coach #${id}? This will fail if they still manage a team (per DB trigger).`)) return;
    try {
        await apiFetch(`/api/coaches/${id}`, { method: 'DELETE' });
        showToast('Coach deleted');
        await viewCoaches();
    } catch(e) { showToast(e.message, 'error'); }
};

/* ─── MATCHES ────────────────────────────────────────────────── */
async function viewMatches() {
    setPage('Matches', 'Game results & box scores');
    topbarActions.innerHTML = `<button class="btn-primary" id="btn-add-match"><i class="fa-solid fa-plus"></i> Add Match</button>`;
    document.getElementById('btn-add-match').onclick = () => openAddMatch();

    const matches = await apiFetch('/api/matches');
    if (!matches.length) {
        pageContent.innerHTML = `<div class="empty-state"><i class="fa-solid fa-whistle"></i><p>No matches found</p></div>`;
        return;
    }
    pageContent.innerHTML = `
    <div class="section-card fade-in">
        <div class="table-toolbar">
            <span style="font-size:13px;color:var(--text-muted)">${matches.length} matches</span>
        </div>
        <div class="table-wrap">
        <table>
            <thead><tr><th>ID</th><th>Date</th><th>Venue</th><th>Winner</th><th>Box Score</th></tr></thead>
            <tbody>
            ${matches.map(m => `
            <tr>
                <td style="color:var(--text-muted)">${m.matchId}</td>
                <td>${m.matchDate || '—'}</td>
                <td>${m.venueName || `Venue #${m.venueId}`}</td>
                <td>${m.winner ? `<span class="winner-badge"><i class="fa-solid fa-trophy"></i>${m.winner}</span>` : '<span style="color:var(--text-muted)">TBD</span>'}</td>
                <td>
                    <button class="btn-icon" title="View box score" onclick="viewBoxScore(${m.matchId})">
                        <i class="fa-solid fa-table-list"></i>
                    </button>
                </td>
            </tr>`).join('')}
            </tbody>
        </table>
        </div>
    </div>`;
}

window.viewBoxScore = async (matchId) => {
    try {
        const rows = await apiFetch(`/api/matches/${matchId}/boxscore`);
        if (!rows.length) { showToast('No performance data for this match', 'error'); return; }
        const winner = rows[0].winner;
        const venue  = rows[0].venue;
        openModal(`Box Score — Match #${matchId}`, `
            <div style="margin-bottom:8px;color:var(--text-muted);font-size:13px">
                <i class="fa-solid fa-location-dot"></i> ${venue || ''} &nbsp;|&nbsp;
                <i class="fa-solid fa-trophy" style="color:var(--green)"></i> ${winner || 'TBD'}
            </div>
            <div style="overflow-x:auto">
            <table style="width:100%;border-collapse:collapse;font-size:13px">
                <thead><tr>
                    ${['Player','Pos','Team','PTS','AST','REB','MIN'].map(h =>
                      `<th style="text-align:left;padding:8px 10px;color:var(--text-muted);font-size:11px;border-bottom:1px solid var(--border)">${h}</th>`
                    ).join('')}
                </tr></thead>
                <tbody>
                ${rows.map(r => `
                <tr>
                    <td style="padding:8px 10px;font-weight:600">${r.player}</td>
                    <td style="padding:8px 10px"><span class="pos-badge">${r.position||'—'}</span></td>
                    <td style="padding:8px 10px;color:var(--text-muted)">${r.team||'—'}</td>
                    <td style="padding:8px 10px;color:var(--primary);font-weight:700">${r.pts}</td>
                    <td style="padding:8px 10px">${r.ast}</td>
                    <td style="padding:8px 10px">${r.reb}</td>
                    <td style="padding:8px 10px;color:var(--text-muted)">${r.min}</td>
                </tr>`).join('')}
                </tbody>
            </table>
            </div>`, () => closeModal());
        // hide submit btn for read-only modal
        document.getElementById('modal-submit').style.display = 'none';
    } catch(e) { showToast(e.message, 'error'); }
};

async function openAddMatch() {
    const venues = await apiFetch('/api/venues');
    const venueOpts = venues.map(v => `<option value="${v.venueId}">${v.venueName} (${v.city})</option>`).join('');
    openModal('Add Match', `
        <div class="form-group"><label>VENUE</label>
            <select id="f-venue">${venueOpts}</select>
        </div>
        <div class="form-group"><label>DATE</label><input type="date" id="f-date" required></div>
        <div class="form-group"><label>WINNER (exact team name)</label><input type="text" id="f-winner" placeholder="e.g. Boston Celtics"></div>
    `, async () => {
        try {
            const res = await apiFetch('/api/matches', {
                method: 'POST',
                body: JSON.stringify({
                    venueId:   parseInt(document.getElementById('f-venue').value),
                    matchDate: document.getElementById('f-date').value,
                    winner:    document.getElementById('f-winner').value,
                })
            });
            closeModal();
            showToast(`Match added (ID: ${res.matchId}) — standings updated`);
            await viewMatches();
        } catch(e) { showToast(e.message, 'error'); }
    });
    document.getElementById('modal-submit').style.display = 'flex';
}

/* ─── STANDINGS ──────────────────────────────────────────────── */
async function viewStandings() {
    setPage('Standings', 'Season win/loss table');

    const seasons = await apiFetch('/api/seasons');
    if (!seasons.length) {
        pageContent.innerHTML = `<div class="empty-state"><i class="fa-solid fa-ranking-star"></i><p>No seasons found</p></div>`;
        return;
    }

    const seasonOpts = seasons.map(s =>
        `<option value="${s.seasonId}">Season ${s.year} (${s.startDate?.slice(0,4)}–${s.endDate?.slice(0,4)})</option>`
    ).join('');

    pageContent.innerHTML = `
    <div class="section-card fade-in">
        <div class="section-card-header">
            <div class="section-card-title"><i class="fa-solid fa-ranking-star"></i> Season Standings</div>
            <select class="season-select" id="season-picker">${seasonOpts}</select>
        </div>
        <div id="standings-body">
            <div class="spinner-wrap"><i class="fa-solid fa-spinner fa-spin"></i></div>
        </div>
    </div>`;

    async function loadStandings(seasonId) {
        document.getElementById('standings-body').innerHTML =
            '<div class="spinner-wrap"><i class="fa-solid fa-spinner fa-spin"></i></div>';
        const rows = await apiFetch(`/api/reports/standings/${seasonId}`);
        if (!rows.length) {
            document.getElementById('standings-body').innerHTML =
                '<div class="empty-state"><p>No data for this season</p></div>';
            return;
        }
        const maxWins = Math.max(...rows.map(r => r.wins), 1);
        document.getElementById('standings-body').innerHTML = `
        <div class="table-wrap">
        <table>
            <thead><tr>
                <th>#</th><th>Team</th><th>City</th>
                <th>W</th><th>L</th><th>GP</th>
                <th style="min-width:160px">Win %</th>
                <th>Coach</th>
            </tr></thead>
            <tbody>
            ${rows.map((r, i) => `
            <tr>
                <td><span class="rank-num ${i===0?'gold':i===1?'silver':i===2?'bronze':''}">${i+1}</span></td>
                <td class="player-name">${r.team}</td>
                <td style="color:var(--text-muted)">${r.city}</td>
                <td style="color:var(--green);font-weight:700">${r.wins}</td>
                <td style="color:var(--red)">${r.losses}</td>
                <td style="color:var(--text-muted)">${r.gamesPlayed}</td>
                <td>
                    <div class="win-bar-wrap">
                        <div class="win-bar-bg">
                            <div class="win-bar-fill" style="width:${r.wins/maxWins*100}%"></div>
                        </div>
                        <span class="win-pct-label">${r.winPct}%</span>
                    </div>
                </td>
                <td style="color:var(--text-muted);font-size:13px">${r.coach || '—'}</td>
            </tr>`).join('')}
            </tbody>
        </table>
        </div>`;
    }

    document.getElementById('season-picker').addEventListener('change', e => loadStandings(e.target.value));
    await loadStandings(seasons[0].seasonId);
}

/* ─── REPORTS ────────────────────────────────────────────────── */
async function viewReports() {
    setPage('Reports', 'Analytics & performance insights');

    const [wins, avgs] = await Promise.all([
        apiFetch('/api/reports/team-wins'),
        apiFetch('/api/reports/career-avgs')
    ]);

    pageContent.innerHTML = `
    <div class="fade-in" style="display:flex;flex-direction:column;gap:24px">

        <div class="section-card">
            <div class="section-card-header">
                <div class="section-card-title"><i class="fa-solid fa-trophy"></i> All-Time Team Win Records</div>
            </div>
            <div class="table-wrap">
            <table>
                <thead><tr><th>#</th><th>Team</th><th>City</th><th>Wins</th><th>Losses</th></tr></thead>
                <tbody>
                ${wins.map((r, i) => `
                <tr>
                    <td><span class="rank-num ${i===0?'gold':i===1?'silver':i===2?'bronze':''}">${i+1}</span></td>
                    <td class="player-name">${r.team}</td>
                    <td style="color:var(--text-muted)">${r.city||'—'}</td>
                    <td style="color:var(--green);font-weight:700">${r.totalWins}</td>
                    <td style="color:var(--red)">${r.totalLosses}</td>
                </tr>`).join('')}
                </tbody>
            </table>
            </div>
        </div>

        <div class="section-card">
            <div class="section-card-header">
                <div class="section-card-title"><i class="fa-solid fa-chart-line"></i> Player Career Averages</div>
            </div>
            <div class="table-wrap">
            <table>
                <thead><tr>
                    <th>#</th><th>Player</th><th>GP</th>
                    <th>PPG</th><th>APG</th><th>RPG</th><th>MPG</th>
                </tr></thead>
                <tbody>
                ${avgs.map((r, i) => `
                <tr>
                    <td><span class="rank-num ${i===0?'gold':i===1?'silver':i===2?'bronze':''}">${i+1}</span></td>
                    <td class="player-name">${r.player}</td>
                    <td style="color:var(--text-muted)">${r.games}</td>
                    <td style="color:var(--primary);font-weight:700">${r.avgPts}</td>
                    <td>${r.avgAst}</td>
                    <td>${r.avgReb}</td>
                    <td style="color:var(--text-muted)">${r.avgMin}</td>
                </tr>`).join('')}
                </tbody>
            </table>
            </div>
        </div>
    </div>`;
}

// ── Boot ──────────────────────────────────────────────────────────
loadView('dashboard');
