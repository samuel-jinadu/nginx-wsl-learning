# NGINX Learning Project

This is my complete NGINX configuration playground, created while following the **[NGINX Handbook](https://www.freecodecamp.org/news/the-nginx-handbook/)** on freeCodeCamp.

It contains everything I learned about NGINX – from static file serving to reverse proxying, load balancing, caching, logging, and more.

---

## 🚀 Quick Start

```bash
git clone https://github.com/samuel-jinadu/nginx-wsl-learning.git
cd nginx-wsl-learning
sudo ./setup.sh
```

That's it. The script will:

1. Backup your existing `/etc/nginx/nginx.conf`
2. Copy my `nginx.conf` to `/etc/nginx/`
3. Copy all site definitions to `/etc/nginx/sites-available/`
4. Create symlinks in `/etc/nginx/sites-enabled/`
5. Test the configuration

Then you can start NGINX with:
```bash
sudo service nginx start
# or
sudo nginx -s reload   # if already running
```

---

## 📂 What's Inside

### `nginx.conf`

The core NGINX configuration with:
- `user www-data;` and `worker_processes auto;`
- Worker connections tuned to `10240`
- Gzip compression enabled for CSS and JavaScript
- Upstream block for load balancing (3 Node.js servers on ports 3001–3003)
- `include /etc/nginx/sites-enabled/*;` – loads all your sites

### `sites-available/`

Each server block is a separate file. Here's what I built:

| File | Server Name | What it does |
|------|-------------|--------------|
| `static-demo.host` | `static-demo.host` | Serves static files with caching, redirects, rewrites, custom 404s, and separate access logging |
| `php.demo` | `php.demo` | Serves PHP via PHP-FPM (FastCGI) |
| `reverse-proxy.demo` | `reverse-proxy.demo` | Proxies to a Node.js app on port 3000 |
| `load-balancer.demo` | `load-balancer.demo` | Load balances traffic across 3 Node.js servers |
| `dynamic-demo.host` | `dynamic-demo.host` | Demonstrates URL variables and location matching |
| `localhost` | `localhost` | Just returns a message – my first NGINX test |
| `virtualhost` | `virtualhost` | Virtual host demo |

### `setup.sh`

One-line setup script that copies everything to the right places.

```bash
#!/bin/bash
sudo cp -b /etc/nginx/nginx.conf /etc/nginx/nginx.conf.backup
sudo cp nginx.conf /etc/nginx/nginx.conf
sudo cp -r sites-available/* /etc/nginx/sites-available/
sudo ln -sf /etc/nginx/sites-available/* /etc/nginx/sites-enabled/
sudo nginx -t
```

---

## 🧪 Prerequisites

To actually *run* these sites, you'll need:

### For `php.demo`
```bash
sudo apt install php-fpm
```

### For the Node.js sites (`reverse-proxy.demo` + `load-balancer.demo`)
```bash
sudo apt install nodejs npm
sudo npm install -g pm2
```

Then start the demo servers:
```bash
pm2 start server-1.js
pm2 start server-2.js
pm2 start server-3.js
```

*(The demo servers are from the NGINX Handbook repo, available at [fhsinchy/nginx-handbook-projects](https://github.com/fhsinchy/nginx-handbook-projects))*.

### For static sites (`static-demo.host`)
```bash
sudo mkdir -p /var/www/static-demo
sudo cp -r path/to/static-demo/* /var/www/static-demo/
sudo chown -R www-data:www-data /var/www/static-demo
```

---

## 🌐 Hosts File Entries

Since these are custom local domains, you need to add them to your hosts file:

### Windows (`C:\Windows\System32\drivers\etc\hosts`)
```
127.0.0.1  static-demo.host
127.0.0.1  php.demo
127.0.0.1  reverse-proxy.demo
127.0.0.1  load-balancer.demo
127.0.0.1  dynamic-demo.host
127.0.0.1  virtualhost
```

### Linux/macOS (`/etc/hosts`)
Same entries.

---

## 🧠 What I Learned

### Server Blocks vs. Main Config
- The **core config** (`nginx.conf`) stays small and clean
- Each **site** has its own file in `sites-available/`
- Enable a site by symlinking to `sites-enabled/`

### Reverse Proxy vs. Load Balancing
- `proxy_pass` sends requests to a single backend
- `upstream` + `proxy_pass` distributes traffic across multiple backends

### Static vs. Dynamic Content
- Static files (CSS, JS, images) are served directly by NGINX
- Dynamic apps (Node.js, PHP) are proxied to separate processes

### Caching & Compression
- `expires 1M` – cache static files for 1 month
- `gzip on` – compress responses to save bandwidth

### PHP via FastCGI
- NGINX doesn't process PHP directly
- `fastcgi_pass` forwards `.php` requests to PHP-FPM via a Unix socket

---

## 🔧 Troubleshooting

### `nginx -t` fails
- Check for missing semicolons (`;`)
- Verify paths in `root`, `access_log`, `fastcgi_pass`
- Make sure `sites-available/*` files have valid syntax

### 502 Bad Gateway (PHP)
- PHP-FPM not running: `sudo service php8.3-fpm status`
- Socket permission: `user www-data;` at top of `nginx.conf`

### 403 Forbidden (Static files)
- File permissions: `sudo chown -R www-data:www-data /var/www/*`

### "File not found" on static-demo
- Make sure `/var/www/static-demo/index.html` exists
- Check `root` path in `static-demo.host`

---

## 📚 Credits

- **Tutorial:** [The NGINX Handbook](https://www.freecodecamp.org/news/the-nginx-handbook/) by Farhan Hasin Chowdhury
- **Learning environment:** Ubuntu 24.04 LTS on WSL2
- **NGINX version:** 1.24.0 (Ubuntu)
