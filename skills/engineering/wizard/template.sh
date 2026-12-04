#!/usr/bin/env bash
#
# 一个向导，一步步引导人类走完一套手动流程。
# 由 /wizard 技能生成。
#
# "STAGES" 标记以上的一切都是向导库：不要手工编辑。
# 请在标记下方撰写各个分步阶段（stage）。

set -euo pipefail

# ──────────────────────────────────────────────────────────────────────────
# 向导库：令人愉悦、一致的 UX，在每个向导中都完全相同。
# ──────────────────────────────────────────────────────────────────────────

if [[ -t 1 ]] && command -v tput >/dev/null 2>&1 && [[ "$(tput colors 2>/dev/null || echo 0)" -ge 8 ]]; then
  BOLD=$(tput bold); DIM=$(tput dim); RESET=$(tput sgr0)
  BLUE=$(tput setaf 4); GREEN=$(tput setaf 2); YELLOW=$(tput setaf 3)
else
  BOLD=""; DIM=""; RESET=""; BLUE=""; GREEN=""; YELLOW=""
fi

# 作者在 stages 小节顶部设定它。
TOTAL_STAGES=0

_STAGE_INDEX=0
ENV_FILE="${ENV_FILE:-.env}"
WRITTEN_ENV=()    # 本次运行写入 ENV_FILE 的各个 KEY
WRITTEN_SECRET=() # 本次运行设置的各个 secret NAME
SKIPPED=()        # 我们没能完成的事项（例如缺少 gh）

# _clear 清屏，使屏幕上只留当前步骤。当输出不是终端时为 no-op，
# 因此管道日志仍保持可读。
_clear() {
  [[ -t 1 ]] || return 0
  if command -v tput >/dev/null 2>&1 && tput clear 2>/dev/null; then return 0; fi
  printf '\033[2J\033[3J\033[H'
}

# banner "Title" 显示开场画面：说明这个向导做什么。
banner() {
  _clear
  printf '\n%s%s  %s%s\n' "$BOLD" "$BLUE" "$1" "$RESET"
  printf '%s  %s 个阶段%s\n\n' "$DIM" "$TOTAL_STAGES" "$RESET"
  printf '%s  你来操作浏览器；这个向导会告诉你确切该做什么，并\n' "$DIM"
  printf '  捕获你复制回来的值。随时可用 Ctrl-C 停止、稍后重新运行，\n'
  printf '  因为它会记住已经保存过的值。%s\n' "$RESET"
  pause "准备好开始了吗？"
}

# stage "Name" 清屏，然后宣布一个阶段并显示进度。
# 清屏使屏幕上只留当前步骤。
stage() {
  _clear
  _STAGE_INDEX=$((_STAGE_INDEX + 1))
  printf '\n%s%s▸ 阶段 %s/%s · %s%s\n' \
    "$BOLD" "$BLUE" "$_STAGE_INDEX" "$TOTAL_STAGES" "$1" "$RESET"
}

# say "..." 打印一行朴素的指令。
say()  { printf '  %s\n' "$1"; }
# step "..." 是人类在浏览器里执行的一个（带编号感的）动作。
step() { printf '  %s•%s %s\n' "$BLUE" "$RESET" "$1"; }
note() { printf '  %s%s%s\n' "$DIM" "$1" "$RESET"; }
warn() { printf '  %s⚠ %s%s\n' "$YELLOW" "$1" "$RESET"; }

# open_url URL 在人类的浏览器中打开 URL，跨平台，含 WSL。
open_url() {
  local url="$1"
  printf '  %s↗ 正在打开%s %s\n' "$GREEN" "$RESET" "$url"
  { if   command -v wslview     >/dev/null 2>&1; then wslview "$url"
    elif command -v explorer.exe >/dev/null 2>&1; then explorer.exe "$url"
    elif command -v xdg-open    >/dev/null 2>&1; then xdg-open "$url"
    elif command -v open        >/dev/null 2>&1; then open "$url"
    else false; fi
  } >/dev/null 2>&1 || warn "无法打开浏览器，请手动访问：$url"
}

# pause "msg" 等待人类确认他们已完成手动的那部分。
pause() {
  printf '  %s%s%s ' "$DIM" "${1:-按回车继续}" "$RESET"
  read -r _ || true
}

# confirm "question" 是 y/N 关卡；回答 yes 时返回成功。
confirm() {
  local reply=""
  printf '  %s? %s [y/N] ' "$YELLOW" "$1"
  read -r reply || true
  [[ "$reply" =~ ^[Yy] ]]
}

# _existing KEY 返回 ENV_FILE 中 KEY 的当前值（若有），并还原 write_env 添加的
# 单引号，或普通 dotenv 双引号值。
_existing() {
  [[ -f "$ENV_FILE" ]] || return 1
  local line value sq="'\\''"; line=$(grep -E "^${1}=" "$ENV_FILE" | tail -n1) || return 1
  value="${line#*=}"
  if [[ "$value" == \'*\' ]]; then value="${value:1:${#value}-2}"; value="${value//"$sq"/\'}"
  elif [[ "$value" == \"*\" ]]; then
    value="${value:1:${#value}-2}"
    [[ "$value" == *[\\\$\"]* ]] && return 1   # 包含转义、$ 或 " 时无法安全解码，重新询问
  fi
  printf '%s' "$value"
}

# ask KEY "Prompt" 读入一个值到 $KEY。重新运行时以现有的 .env 值作为
# 默认项（按回车即保留）。输入可见（非机密），用 Readline 编辑。
# 遇到 EOF 且没有输入时返回失败。
ask() {
  local key="$1" prompt="$2" current input s=$'\001' e=$'\002' p rc=0
  current=$(_existing "$key" || true)
  # Readline 需要用 \001..\002 包住颜色代码，才能定位光标。
  p="  $s$BOLD$e$prompt$s$RESET$e "
  [[ -n "$current" ]] && p+="$s$DIM$e[按回车保留当前值]$s$RESET$e "
  read -e -r -p "$p" input || rc=1
  if (( rc )) && [[ -z "$input" ]]; then return 1; fi
  [[ -z "$input" && -n "$current" ]] && input="$current"
  printf -v "$key" '%s' "$input"
}

# ask_secret KEY "Prompt" 同 ask，但输入被隐藏。
ask_secret() {
  local key="$1" prompt="$2" current input rc=0
  current=$(_existing "$key" || true)
  if [[ -n "$current" ]]; then
    printf '  %s%s%s %s[按回车保留当前值]%s ' "$BOLD" "$prompt" "$RESET" "$DIM" "$RESET"
  else
    printf '  %s%s%s ' "$BOLD" "$prompt" "$RESET"
  fi
  read -rs input || rc=1
  printf '\n'
  if (( rc )) && [[ -z "$input" ]]; then return 1; fi
  [[ -z "$input" && -n "$current" ]] && input="$current"
  printf -v "$key" '%s' "$input"
}

# write_env KEY VALUE 把 KEY='VALUE' upsert 进 ENV_FILE（替换任何已有的那一行），
# 并设置 $KEY。幂等。以 0600 权限创建 ENV_FILE；写入时跟随符号链接，
# 并保留已有文件的权限。
write_env() {
  local key="$1" value="$2" tmp sq="'\\''"
  [[ -e "$ENV_FILE" ]] || (umask 077 && : > "$ENV_FILE")
  tmp=$(mktemp)
  grep -vE "^${key}=" "$ENV_FILE" > "$tmp" || true
  printf "%s='%s'\n" "$key" "${value//\'/$sq}" >> "$tmp"
  cat "$tmp" > "$ENV_FILE"
  rm -f "$tmp"
  printf -v "$key" '%s' "$value"
  WRITTEN_ENV+=("$key")
  printf '  %s✓ 已写入%s %s → %s\n' "$GREEN" "$RESET" "$key" "$ENV_FILE"
}

# set_secret NAME VALUE 通过 gh 设置一个 GitHub Actions 仓库 secret。
# 当 gh 不可用或未鉴权时，回退为一条警告（并记录下来）。
set_secret() {
  local name="$1" value="$2"
  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    if printf '%s' "$value" | gh secret set "$name" >/dev/null 2>&1; then
      WRITTEN_SECRET+=("$name")
      printf '  %s✓ 已设置%s GitHub secret %s\n' "$GREEN" "$RESET" "$name"
      return
    fi
  fi
  SKIPPED+=("GitHub secret $name（请手动设置：gh secret set $name）")
  warn "已跳过 GitHub secret $name：gh 尚未就绪，请稍后设置"
}

# set_var NAME VALUE 设置一个 GitHub Actions 仓库 variable（非机密）。
set_var() {
  local name="$1" value="$2"
  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    if gh variable set "$name" --body "$value" >/dev/null 2>&1; then
      printf '  %s✓ 已设置%s GitHub variable %s\n' "$GREEN" "$RESET" "$name"
      return
    fi
  fi
  SKIPPED+=("GitHub variable $name")
  warn "已跳过 GitHub variable $name，gh 尚未就绪，请稍后设置"
}

# finish 清屏，然后给出一份收尾摘要，列出所有已配置项。
finish() {
  _clear
  printf '\n%s%s  ✓ 设置完成%s\n' "$BOLD" "$GREEN" "$RESET"
  (( ${#WRITTEN_ENV[@]} ))    && note "已向 $ENV_FILE 写入 ${#WRITTEN_ENV[@]} 个值：${WRITTEN_ENV[*]}"
  (( ${#WRITTEN_SECRET[@]} )) && note "已设置 ${#WRITTEN_SECRET[@]} 个 GitHub secret：${WRITTEN_SECRET[*]}"
  if (( ${#SKIPPED[@]} )); then
    printf '\n'; warn "仍需手动完成："
    for s in "${SKIPPED[@]}"; do note "  - $s"; done
  fi
  printf '\n'
}

# ──────────────────────────────────────────────────────────────────────────
# STAGES：撰写这个小节。人类每走一步就对应一个 stage()。
# 替换下方的示例。把 TOTAL_STAGES 设为与你所写阶段数一致。
# 将所有阶段放在 run_wizard 里，并保持最后一行原样：这样 bash 就会在第一次
# 提示之前解析整个文件，运行中途的编辑便不会破坏它。
# ──────────────────────────────────────────────────────────────────────────

run_wizard() {

TOTAL_STAGES=1

banner "Stripe 设置"

# ── 示例阶段：替换成你真实的步骤 ───────────────────────────
stage "Stripe：API 密钥"
say "我们会取得你的 Stripe 测试密钥，并保存下来用于本地开发 + CI。"
open_url "https://dashboard.stripe.com/test/apikeys"
step "在 API keys 页面，复制 Publishable key（以 pk_test_ 开头）。"
ask STRIPE_PUBLISHABLE_KEY "粘贴 publishable key："
step "在 Secret key 那一行点击 'Reveal test key'，然后复制它。"
ask_secret STRIPE_SECRET_KEY "粘贴 secret key："
write_env STRIPE_PUBLISHABLE_KEY "$STRIPE_PUBLISHABLE_KEY"
write_env STRIPE_SECRET_KEY "$STRIPE_SECRET_KEY"
set_secret STRIPE_SECRET_KEY "$STRIPE_SECRET_KEY"   # CI 需要这一个
# ──────────────────────────────────────────────────────────────────────────

finish
}

run_wizard "$@"; exit
