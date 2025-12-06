function showAlert(msg, type = 'info') {
    const c = document.getElementById('alertContainer');
    c.innerHTML = '';
    const d = document.createElement('div');
    d.className = `alert alert-${type} alert-dismissible fade show alert-custom`;
    d.setAttribute('role', 'alert');
    const i = document.createElement('i');
    i.className = `fas fa-${{success:'check-circle',danger:'exclamation-circle',warning:'exclamation-triangle',info:'info-circle'}[type]||'info-circle'} me-2`;
    d.appendChild(i);
    d.appendChild(document.createTextNode(msg));
    const b = document.createElement('button');
    b.type = 'button';
    b.className = 'btn-close';
    b.setAttribute('data-bs-dismiss', 'alert');
    d.appendChild(b);
    c.appendChild(d);
    setTimeout(() => {d.classList.remove('show');setTimeout(() => d.remove(), 150);}, 5000);
}

function formatBytes(b) {
    if (b === 0) return '0 Bytes';
    const k = 1024, s = ['Bytes', 'KB', 'MB', 'GB'];
    const i = Math.floor(Math.log(b) / Math.log(k));
    return Math.round(b / Math.pow(k, i) * 100) / 100 + ' ' + s[i];
}

async function loadPlugins() {
    try {
        const r = await fetch('/api/plugins');
        const d = await r.json();
        const l = document.getElementById('pluginsList');

        if (!d.plugins || d.plugins.length === 0) {
            l.innerHTML = '<div class="text-center py-4 text-muted"><i class="fas fa-box-open" style="font-size: 3em; margin-bottom: 15px;"></i><p>No plugins available</p><p class="small">Upload a plugin via the admin portal to get started</p></div>';
            return;
        }

        l.innerHTML = '';
        d.plugins.forEach(p => {
            const item = document.createElement('div');
            item.className = 'plugin-item';
            const flex = document.createElement('div');
            flex.className = 'd-flex justify-content-between align-items-center';
            const info = document.createElement('div');
            const h = document.createElement('h6');
            h.className = 'mb-1';
            const pi = document.createElement('i');
            pi.className = 'fas fa-puzzle-piece me-2 text-primary';
            h.appendChild(pi);
            h.appendChild(document.createTextNode(p.name));
            info.appendChild(h);
            const meta = document.createElement('small');
            meta.className = 'text-muted';
            const hi = document.createElement('i');
            hi.className = 'fas fa-hdd me-1';
            meta.appendChild(hi);
            meta.appendChild(document.createTextNode(formatBytes(p.size)));
            const ci = document.createElement('i');
            ci.className = 'fas fa-calendar ms-3 me-1';
            meta.appendChild(ci);
            meta.appendChild(document.createTextNode(new Date(p.uploadDate).toLocaleString()));
            info.appendChild(meta);
            const bd = document.createElement('div');
            const btn = document.createElement('button');
            btn.className = 'btn btn-info btn-sm btn-custom';
            btn.onclick = () => window.open('/plugins/' + encodeURIComponent(p.name), '_blank');
            const ei = document.createElement('i');
            ei.className = 'fas fa-eye me-1';
            btn.appendChild(ei);
            btn.appendChild(document.createTextNode('Download'));
            bd.appendChild(btn);
            flex.appendChild(info);
            flex.appendChild(bd);
            item.appendChild(flex);
            l.appendChild(item);
        });
    } catch (e) {
        const l = document.getElementById('pluginsList');
        l.innerHTML = '';
        const a = document.createElement('div');
        a.className = 'alert alert-danger alert-custom';
        const i = document.createElement('i');
        i.className = 'fas fa-exclamation-circle me-2';
        a.appendChild(i);
        a.appendChild(document.createTextNode('Failed to load plugins: ' + e.message));
        l.appendChild(a);
    }
}

function showInstalledPluginsMessage() {
    document.getElementById('installedPluginsList').innerHTML = '<div class="text-center py-4 text-muted"><i class="fas fa-inbox" style="font-size: 3em; margin-bottom: 15px;"></i><p>No plugins installed yet</p><p class="small text-warning"><i class="fas fa-info-circle me-1"></i>Note: Plugin installation feature is currently in beta</p></div>';
}

function clearFileSelection() {
    const pf = document.getElementById('pluginFile');
    if (pf) {
        pf.value = '';
        document.getElementById('fileInfo').classList.add('d-none');
    }
}

const uz = document.getElementById('uploadZone');
const pf = document.getElementById('pluginFile');
const uf = document.getElementById('uploadForm');

if (uz && pf) {
    uz.addEventListener('click', e => e.target.id !== 'pluginFile' && pf.click());
    uz.addEventListener('dragover', e => {e.preventDefault();uz.classList.add('dragover');});
    uz.addEventListener('dragleave', () => uz.classList.remove('dragover'));
    uz.addEventListener('drop', e => {
        e.preventDefault();
        uz.classList.remove('dragover');
        if (e.dataTransfer.files.length > 0) {
            pf.files = e.dataTransfer.files;
            const f = pf.files[0];
            document.getElementById('fileName').textContent = f.name + ' (' + formatBytes(f.size) + ')';
            document.getElementById('fileInfo').classList.remove('d-none');
        }
    });
    pf.addEventListener('change', () => {
        const f = pf.files[0];
        if (f) {
            document.getElementById('fileName').textContent = f.name + ' (' + formatBytes(f.size) + ')';
            document.getElementById('fileInfo').classList.remove('d-none');
        }
    });

    if (uf) {
        uf.addEventListener('submit', async e => {
            e.preventDefault();
            if (!pf.files[0]) {
                showAlert('Please select a plugin file', 'warning');
                return;
            }
            const ls = document.getElementById('loadingSpinner');
            ls.style.display = 'block';
            try {
                const r = await fetch('/api/plugins/upload', {method: 'POST', body: new FormData(uf)});
                const d = await r.json();
                ls.style.display = 'none';
                if (r.ok) {
                    showAlert('Plugin uploaded successfully!', 'success');
                    pf.value = '';
                    document.getElementById('fileInfo').classList.add('d-none');
                    await loadPlugins();
                } else {
                    showAlert(d.error || 'Upload failed', 'danger');
                }
            } catch (e) {
                ls.style.display = 'none';
                showAlert('Upload failed: ' + e.message, 'danger');
            }
        });
    }
}

document.addEventListener('DOMContentLoaded', () => {
    loadPlugins();
    showInstalledPluginsMessage();
    setInterval(loadPlugins, 30000);
});
