#!/usr/bin/env bash
# Install 4 video skills for Claude Code AND terminal use (macOS or Linux).
#   Skills: hyperframes, ffmpeg-skill, video-use, video-shotcraft  -> ~/.claude/skills
#   Terminal: hyperframes, ffx <tool>, vuse <helper>, shotcraft <remotion args>
# Safe to re-run. Each step is non-fatal.
D=~/Developer; B=~/.local/bin
mkdir -p "$D" "$B" ~/.claude/skills
if ! command -v ffmpeg >/dev/null; then
  if command -v brew >/dev/null; then brew install ffmpeg; else sudo apt-get install -y ffmpeg || true; fi
fi
npm i -g hyperframes ffmpeg-skill --no-audit --no-fund || true
npx -y hyperframes skills update || true
ffmpeg-skill setup --no-ffmpeg || npx -y ffmpeg-skill setup --no-ffmpeg || true
test -d "$D/video-use" || git clone -q --depth 1 https://github.com/browser-use/video-use "$D/video-use"
python3 -m pip install -q -e "$D/video-use" || python3 -m pip install -q --user -e "$D/video-use" || true
ln -sfn "$D/video-use" ~/.claude/skills/video-use
test -d "$D/video-shotcraft" || git clone -q --depth 1 https://github.com/Vincentwei1021/video-shotcraft "$D/video-shotcraft"
(cd "$D/video-shotcraft/template" && npm ci --no-audit --no-fund) || true
ln -sfn "$D/video-shotcraft" ~/.claude/skills/video-shotcraft
cat > "$B/ffx" <<'EOF'
#!/usr/bin/env bash
# ffx <tool> [args] -> ffmpeg-skill scripts/<tool>.py ; no args lists tools
S="$HOME/.claude/skills/ffmpeg-skill/scripts"
[ -z "$1" ] && { ls "$S" | grep -v '^_' | sed 's/\.py$//'; exit 0; }
t="$1"; shift; exec python3 "$S/$t.py" "$@"
EOF
cat > "$B/vuse" <<'EOF'
#!/usr/bin/env bash
# vuse <helper> [args] -> video-use helpers/<helper>.py ; loads .env (ELEVENLABS_API_KEY)
R="$HOME/Developer/video-use"
[ -z "$1" ] && { ls "$R/helpers" | sed 's/\.py$//'; exit 0; }
[ -f "$R/.env" ] && { set -a; . "$R/.env"; set +a; }
t="$1"; shift; exec python3 "$R/helpers/$t.py" "$@"
EOF
cat > "$B/shotcraft" <<'EOF'
#!/usr/bin/env bash
# shotcraft [remotion args] -> Remotion in the video-shotcraft template (e.g. shotcraft studio)
cd "$HOME/Developer/video-shotcraft/template" && exec npx remotion "$@"
EOF
chmod +x "$B/ffx" "$B/vuse" "$B/shotcraft"
for rc in ~/.zshrc ~/.bashrc; do
  [ -f "$rc" ] || [ "$rc" = ~/.zshrc -a "$(uname)" = Darwin ] || continue
  grep -q '.local/bin' "$rc" 2>/dev/null || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$rc"
done
echo "Done. Open a new terminal, then try: ffx | vuse | shotcraft --version | hyperframes --version"
