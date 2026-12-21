#!/usr/bin/env bash
# tiktok_dump.sh — Organized TikTok profile archiver powered by yt-dlp
# Part of AntiGem-Skills (social-media/clone/tiktok-dump-id)
# License: GPL-3.0

set -euo pipefail

OUT_DIR="${HOME}/tiktok_archives"
MODE="full"           # full | videos | meta
WITH_COMMENTS=1
WITH_THUMBNAILS=1
WITH_DESC=1
EXTRACT_COMMENTS=0
LIMIT=""
COOKIES=""
MIN_SLEEP=2
MAX_SLEEP=5
DRY_RUN=0
DO_SETUP=0
AUTO_YES=0
LIST_FILE=""
URLS=()

usage() {
  cat <<'EOF'
Usage: tiktok_dump.sh [OPTIONS]

Setup:
  --setup               Check dependencies (yt-dlp, python3, ffmpeg) and install if approved
  -y, --yes             Skip confirmation prompt during --setup (only use after user approval)

Targets (provide at least one unless using --setup):
  -u, --url <target>    TikTok @username or profile URL (repeatable)
  -f, --file <path>     Text file with one @username or profile URL per line

Output & Mode:
  -o, --out <dir>       Base output directory (default: ~/tiktok_archives)
  -m, --mode <mode>     full | videos | meta (default: full)
                          full   = videos + metadata + descriptions (+ optional comments/thumbnails)
                          videos = videos only
                          meta   = metadata/comments/thumbnails/descriptions only (--skip-download)
  --comments            Include comments in .info.json (default in full/meta)
  --no-comments         Skip comments
  --thumbnails          Download cover thumbnails (default in full/meta)
  --no-thumbnails       Skip thumbnails
  --extract-comments    Export readable comments/*.txt and comments/*.json from .info.json

Limits & Auth:
  -l, --limit <N>       Max videos to fetch per account (--playlist-end N)
  --cookies <path>      Path to Netscape cookies.txt for blocked/rate-limited profiles
  --min-sleep <sec>     Minimum delay between requests (default: 2)
  --max-sleep <sec>     Maximum delay between requests (default: 5)

Other:
  --dry-run             Print yt-dlp commands without downloading
  -h, --help            Show this help message
EOF
}

is_termux() {
  [[ -n "${TERMUX_VERSION:-}" ]] || [[ "${PREFIX:-}" == *com.termux* ]] || [[ -d "/data/data/com.termux" ]] || [[ "${HOME}" == *ai.antigem* ]]
}

normalize_url() {
  local raw="$1"
  raw="$(printf '%s' "$raw" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
  [[ -z "$raw" || "$raw" == \#* ]] && return 1
  if [[ "$raw" =~ ^https?:// ]]; then
    printf '%s\n' "$raw"
  else
    raw="${raw#@}"
    printf 'https://www.tiktok.com/@%s\n' "$raw"
  fi
}

extract_handle() {
  local url="$1"
  if [[ "$url" =~ tiktok\.com/@([^/?#]+) ]]; then
    printf '%s\n' "${BASH_REMATCH[1]}"
  else
    printf 'account\n'
  fi
}

run_setup() {
  echo "=== tiktok-dump-id Setup Check ==="
  local missing_sys=()
  command -v python3 >/dev/null 2>&1 || missing_sys+=("python3")
  command -v ffmpeg  >/dev/null 2>&1 || missing_sys+=("ffmpeg")

  local has_ytdlp=0
  command -v yt-dlp >/dev/null 2>&1 && has_ytdlp=1

  echo "python3 : $(command -v python3 >/dev/null 2>&1 && python3 --version || echo 'MISSING')"
  echo "ffmpeg  : $(command -v ffmpeg  >/dev/null 2>&1 && ffmpeg -version | head -n1 || echo 'MISSING')"
  echo "yt-dlp  : $([[ $has_ytdlp -eq 1 ]] && yt-dlp --version || echo 'MISSING')"

  if [[ ${#missing_sys[@]} -eq 0 && $has_ytdlp -eq 1 ]]; then
    echo "All required tools are installed!"
    return 0
  fi

  local install_cmd=""
  if is_termux; then
    local pkgs=()
    [[ ${#missing_sys[@]} -gt 0 ]] && pkgs+=("${missing_sys[@]}")
    [[ $has_ytdlp -eq 0 ]] && pkgs+=("python")
    install_cmd="pkg update && pkg install -y ${pkgs[*]} && pip install -U yt-dlp"
  elif command -v apt-get >/dev/null 2>&1; then
    install_cmd="sudo apt-get update && sudo apt-get install -y python3 python3-pip ffmpeg && pip3 install -U yt-dlp"
  elif command -v brew >/dev/null 2>&1; then
    install_cmd="brew install python ffmpeg yt-dlp"
  else
    install_cmd="Install python3, ffmpeg, and run: pip install -U yt-dlp"
  fi

  echo ""
  echo "Suggested install command:"
  echo "  $install_cmd"

  if [[ $AUTO_YES -eq 0 ]]; then
    read -r -p "Install missing dependencies now? [y/N]: " ans
    if [[ ! "$ans" =~ ^[Yy]$ ]]; then
      echo "Setup cancelled. No packages were installed."
      exit 0
    fi
  fi

  if is_termux; then
    if [[ ${#missing_sys[@]} -gt 0 ]]; then
      pkg update
      for p in "${missing_sys[@]}"; do
        if [[ "$p" == "python3" ]]; then
          pkg install -y python
        else
          pkg install -y "$p"
        fi
      done
    fi
    if [[ $has_ytdlp -eq 0 ]]; then
      if command -v pkg >/dev/null 2>&1 && pkg show yt-dlp >/dev/null 2>&1; then
        pkg install -y yt-dlp
      else
        pip install -U yt-dlp
      fi
    fi
  elif command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y python3 python3-pip ffmpeg
    [[ $has_ytdlp -eq 0 ]] && pip3 install -U yt-dlp
  elif command -v brew >/dev/null 2>&1; then
    brew install python ffmpeg yt-dlp
  else
    echo "Please install python3, ffmpeg, and yt-dlp manually."
    exit 1
  fi

  echo "Setup complete!"
}

extract_readable_comments() {
  local account_dir="$1"
  local meta_dir="${account_dir}/metadata"
  local out_dir="${account_dir}/comments"
  [[ -d "$meta_dir" ]] || return 0
  mkdir -p "$out_dir"

  python3 - "$meta_dir" "$out_dir" <<'PY'
import glob, json, os, sys

meta_dir, out_dir = sys.argv[1], sys.argv[2]
files = sorted(glob.glob(os.path.join(meta_dir, "*.info.json")))
summary_lines = []
total_comments = 0

for fp in files:
    try:
        with open(fp, "r", encoding="utf-8") as f:
            data = json.load(f)
    except Exception:
        continue
    comments = data.get("comments") or []
    base = os.path.basename(fp).replace(".info.json", "")
    vid_id = data.get("id", base)
    title = (data.get("title") or data.get("description") or "").replace("\n", " ")[:100]
    total_comments += len(comments)
    summary_lines.append(f"{base} | id={vid_id} | comments={len(comments)} | {title}")

    if not comments:
        continue

    out_json = os.path.join(out_dir, f"{base}_comments.json")
    with open(out_json, "w", encoding="utf-8") as f:
        json.dump(comments, f, ensure_ascii=False, indent=2)

    out_txt = os.path.join(out_dir, f"{base}_comments.txt")
    with open(out_txt, "w", encoding="utf-8") as f:
        f.write(f"Video: {data.get('webpage_url', vid_id)}\n")
        f.write(f"Title: {title}\n")
        f.write(f"Total comments exported: {len(comments)}\n")
        f.write("-" * 50 + "\n")
        for c in comments:
            author = c.get("author") or c.get("author_id") or "unknown"
            likes = c.get("like_count", 0)
            text = (c.get("text") or "").replace("\n", " ")
            ts = c.get("timestamp") or ""
            parent = c.get("parent", "root")
            prefix = "  ↳ " if parent not in ("root", None, "") else ""
            f.write(f"{prefix}[{author}] (likes={likes}, ts={ts}): {text}\n")

with open(os.path.join(out_dir, "comments_summary.txt"), "w", encoding="utf-8") as f:
    f.write(f"Videos scanned: {len(files)}\nTotal comments exported: {total_comments}\n\n")
    f.write("\n".join(summary_lines) + "\n")

print(f"Exported {total_comments} comments across {len(files)} video metadata files -> {out_dir}")
PY
}

# Parse args
while [[ $# -gt 0 ]]; do
  case "$1" in
    --setup) DO_SETUP=1; shift ;;
    -y|--yes) AUTO_YES=1; shift ;;
    -u|--url) URLS+=("$2"); shift 2 ;;
    -f|--file) LIST_FILE="$2"; shift 2 ;;
    -o|--out) OUT_DIR="$2"; shift 2 ;;
    -m|--mode) MODE="$2"; shift 2 ;;
    --comments) WITH_COMMENTS=1; shift ;;
    --no-comments) WITH_COMMENTS=0; shift ;;
    --thumbnails) WITH_THUMBNAILS=1; shift ;;
    --no-thumbnails) WITH_THUMBNAILS=0; shift ;;
    --extract-comments) EXTRACT_COMMENTS=1; shift ;;
    -l|--limit) LIMIT="$2"; shift 2 ;;
    --cookies) COOKIES="$2"; shift 2 ;;
    --min-sleep) MIN_SLEEP="$2"; shift 2 ;;
    --max-sleep) MAX_SLEEP="$2"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1"; usage; exit 1 ;;
  esac
done

# Validate mode
if [[ "$MODE" != "full" && "$MODE" != "videos" && "$MODE" != "meta" ]]; then
  echo "Invalid --mode '$MODE'. Choose: full, videos, or meta."
  exit 1
fi

if [[ $DO_SETUP -eq 1 ]]; then
  run_setup
  if [[ ${#URLS[@]} -eq 0 && -z "$LIST_FILE" ]]; then
    exit 0
  fi
fi

# Ensure yt-dlp exists before dumping
if [[ $DRY_RUN -eq 0 ]] && ! command -v yt-dlp >/dev/null 2>&1; then
  echo "yt-dlp is not installed. Run with --setup first:"
  echo "  bash $0 --setup"
  exit 1
fi

# Collect normalized URLs
TARGET_URLS=()
for u in "${URLS[@]}"; do
  if norm="$(normalize_url "$u")"; then
    TARGET_URLS+=("$norm")
  fi
done

if [[ -n "$LIST_FILE" ]]; then
  if [[ ! -f "$LIST_FILE" ]]; then
    echo "File not found: $LIST_FILE"
    exit 1
  fi
  while IFS= read -r line || [[ -n "$line" ]]; do
    if norm="$(normalize_url "$line")"; then
      TARGET_URLS+=("$norm")
    fi
  done < "$LIST_FILE"
fi

if [[ ${#TARGET_URLS[@]} -eq 0 ]]; then
  echo "No TikTok target provided. Use -u @username or -f accounts.txt."
  usage
  exit 1
fi

# Expand leading ~ in paths
OUT_DIR="${OUT_DIR/#\~/$HOME}"
[[ -n "$COOKIES" ]] && COOKIES="${COOKIES/#\~/$HOME}"

mkdir -p "$OUT_DIR"

for url in "${TARGET_URLS[@]}"; do
  handle="$(extract_handle "$url")"
  account_dir="${OUT_DIR}/${handle}"
  mkdir -p "$account_dir"

  cmd=(yt-dlp "$url"
    -o "${account_dir}/videos/%(upload_date)s_%(id)s.%(ext)s"
    --download-archive "${account_dir}/archive.txt"
    --ignore-errors
    --sleep-interval "$MIN_SLEEP"
    --max-sleep-interval "$MAX_SLEEP"
  )

  if [[ "$MODE" == "full" || "$MODE" == "meta" ]]; then
    cmd+=(-o "infojson:${account_dir}/metadata/%(upload_date)s_%(id)s.%(ext)s" --write-info-json)
    [[ $WITH_DESC -eq 1 ]] && cmd+=(-o "description:${account_dir}/descriptions/%(upload_date)s_%(id)s.%(ext)s" --write-description)
    [[ $WITH_THUMBNAILS -eq 1 ]] && cmd+=(-o "thumbnail:${account_dir}/thumbnails/%(upload_date)s_%(id)s.%(ext)s" --write-thumbnail)
    [[ $WITH_COMMENTS -eq 1 ]] && cmd+=(--write-comments)
  fi

  if [[ "$MODE" == "meta" ]]; then
    cmd+=(--skip-download)
  fi

  if [[ -n "$LIMIT" ]]; then
    cmd+=(--playlist-end "$LIMIT")
  fi

  if [[ -n "$COOKIES" ]]; then
    cmd+=(--cookies "$COOKIES")
  fi

  echo ""
  echo "=== Target: @${handle} (${url}) ==="
  echo "Folder : ${account_dir}"
  echo "Mode   : ${MODE} | comments=${WITH_COMMENTS} | thumbnails=${WITH_THUMBNAILS} | limit=${LIMIT:-all}"

  if [[ $DRY_RUN -eq 1 ]]; then
    printf 'DRY-RUN: '
    printf '%q ' "${cmd[@]}"
    echo ""
    continue
  fi

  "${cmd[@]}"

  if [[ $EXTRACT_COMMENTS -eq 1 && ( "$MODE" == "full" || "$MODE" == "meta" ) ]]; then
    extract_readable_comments "$account_dir"
  fi
done

echo ""
echo "Done! Archives saved under: ${OUT_DIR}"
