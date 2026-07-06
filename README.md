# 🍿 Movie Night

A lightweight, self-hosted streaming player optimized for watching movies with friends. Bundles a cinematic, glassmorphism Tailwind CSS frontend directly into an SRS (Simple Realtime Server) Docker container for seamless, low-latency playback.

## ✨ Why this stack?

When streaming to friends while chatting on Discord, stability and simplicity are key. 
This project uses **HTTP-FLV** instead of WebRTC or HLS. 

- **Cloudflare Friendly:** Unlike WebRTC (which relies on UDP and gets blocked by Cloudflare's standard proxy), HTTP-FLV rides entirely on standard TCP/HTTP. This means it routes perfectly through Cloudflare and HAProxy ingress gateways.
- **Low Latency:** Delivers a highly stable 1-3 second latency—perfectly fine for watching a movie together.
- **Zero Config Backend:** The entire frontend is injected directly into the official `ossrs/srs:6` Docker image, serving both the web UI and the video stream from the exact same lightweight container without needing a separate Nginx web server.

## 🚀 Getting Started

You can deploy this server using standard Docker port-mapping, or using Macvlan to give the container its own dedicated IP on your local network.

### Option 1: Standard Deployment (Port Mapped)
Run the standard docker-compose file:
```bash
docker-compose up -d --build
```
This exposes:
- `1935`: RTMP Ingestion (for OBS)
- `8080`: Web UI & HTTP-FLV Stream Delivery
- `1985`: SRS Internal API

### Option 2: Macvlan Deployment (Dedicated IP)
If you want the container to have its own dedicated IP address (bypassing Docker's internal NAT), edit the `docker-compose.macvlan.yml` file to match your router's subnet, gateway, and desired IP.

Then deploy using:
```bash
docker-compose -f docker-compose.macvlan.yml up -d --build
```

## 🎥 OBS Studio Configuration

Open OBS Studio (or any RTMP broadcaster) and use these settings to broadcast to your server:

- **Service:** `Custom`
- **Server:** `rtmp://<YOUR_SERVER_IP>:1935/live`
- **Stream Key:** `livestream` 

*(Note: The web player explicitly expects the key `livestream` for the default connection).*

### Recommended OBS Video Settings for Movies
Movies don't need 60fps Twitch-level settings. Optimize for visual quality and stable streaming:
- **Resolution:** 1920x1080 (1080p)
- **FPS:** 24 or 30 (Matches native movie frame rates)
- **Video Bitrate:** 4000 Kbps - 6000 Kbps 
- **Keyframe Interval:** 2 seconds

## 📺 Viewing the Stream

1. Visit your hosted domain (e.g., `https://movienight.yourdomain.com`).
2. Click **Connect** on the top right.
3. Enjoy the movie!
*(If the stream ever buffers or hangs, simply hover your mouse over the video and click the floating refresh button in the top right corner).*

## 🔒 Security Recommendations for Public Deployments

If you are exposing this server to the public internet through a reverse proxy (like HAProxy, Nginx, or Caddy), it is **highly recommended** to implement Path Restriction ACLs. 

SRS has built-in APIs and dashboards that you do not want outsiders accessing. You should configure your ingress gateway to **strictly allow** only the paths required for the web player and the video stream, and aggressively drop (e.g., `403 Forbidden`) everything else.

**Paths to Allow:**
- `/` (Root player)
- `/index.html` (The player HTML)
- `/favicon.ico` (Browser icon)
- `/live/*` (The HTTP-FLV video payload)

By blocking everything else, you ensure that external users cannot access the SRS API (`/api/`) or any internal settings.

## 🛠 Tech Stack
- [SRS (Simple Realtime Server)](https://github.com/ossrs/srs) - High-efficiency RTMP/HTTP-FLV server.
- [mpegts.js](https://github.com/xqq/mpegts.js) - HTML5 HTTP-FLV player.
- [Tailwind CSS v4](https://tailwindcss.com) - Modern, utility-first styling (via CDN).
