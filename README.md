# cloudflare-tunnel

Temporary public `https://….trycloudflare.com` link for anything running on this laptop.
No Cloudflare account needed. The link changes every time the tunnel starts.

**One command:** `.\tunnel.ps1 3000` prints the link and copies it. `.\tunnel.ps1 stop` closes it.

**Docker Desktop only:**

1. Once: `docker compose up -d --build` in this folder.
2. Put the port or URL in `config/url.txt`.
3. Containers → `cloudflare-tunnel` → ▶ Start. The link is in its **Logs** tab.
4. ■ Stop closes the tunnel. To tunnel something else, edit `config/url.txt` and Start again.

Anyone with the link can reach the tunnelled app while it runs.

---

**Author:** Shivam Pandey

**Company:** Samagram Technologies Private Limited
**Website:** https://samagram.app
