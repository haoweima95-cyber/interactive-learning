#!/bin/bash
# convert_docx_to_md.sh — 批量将 .docx 文件转换为 .md 文件
#
# 用法：
#   ./convert_docx_to_md.sh                    # 转换当前目录下所有 .docx
#   ./convert_docx_to_md.sh /path/to/dir       # 转换指定目录下所有 .docx
#   ./convert_docx_to_md.sh file1.docx file2.docx  # 转换指定文件
#
# 依赖：pandoc
# 安装：brew install pandoc (macOS) / apt-get install pandoc (Linux) / winget install pandoc (Windows)

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

check_pandoc() {
    if ! command -v pandoc &> /dev/null; then
        echo -e "${RED}[错误] 未找到 pandoc。请先安装。${NC}"
        echo ""
        echo "安装方法："
        echo "  macOS:  brew install pandoc"
        echo "  Linux:  sudo apt-get install pandoc"
        echo "  Windows: winget install pandoc"
        echo "  或访问: https://pandoc.org/installing.html"
        exit 1
    fi
}

convert_one() {
    local input="$1"
    local output="${input%.docx}.md"

    if [[ ! "$input" =~ \.docx$ ]]; then
        echo -e "${YELLOW}[跳过] $input — 不是 .docx 文件${NC}"
        return 0
    fi

    if [[ ! -f "$input" ]]; then
        echo -e "${YELLOW}[跳过] $input — 文件不存在${NC}"
        return 0
    fi

    echo -n "转换: $input ... "

    if pandoc "$input" \
        --from docx \
        --to markdown-smart \
        --wrap=none \
        --markdown-headings=atx \
        -o "$output" 2>/dev/null; then

        local output_lines=$(wc -l < "$output" 2>/dev/null | tr -d ' ')
        local output_size=$(wc -c < "$output" 2>/dev/null | tr -d ' ')
        echo -e "${GREEN}完成${NC} → $output ($output_lines 行, $output_size bytes)"
    else
        echo -e "${RED}失败${NC}"
        return 1
    fi
}

main() {
    check_pandoc

    local files=()
    local count=0
    local failed=0

    if [[ $# -eq 0 ]]; then
        shopt -s nullglob
        for f in *.docx; do
            files+=("$f")
        done
        shopt -u nullglob

        if [[ ${#files[@]} -eq 0 ]]; then
            echo "当前目录没有 .docx 文件。"
            echo "用法：$0 [目录路径 | 文件1.docx 文件2.docx ...]"
            exit 0
        fi
    elif [[ -d "$1" ]]; then
        shopt -s nullglob
        for f in "$1"/*.docx; do
            files+=("$f")
        done
        shopt -u nullglob

        if [[ ${#files[@]} -eq 0 ]]; then
            echo "目录 $1 中没有 .docx 文件。"
            exit 0
        fi
    else
        for f in "$@"; do
            files+=("$f")
        done
    fi

    echo "========================================="
    echo "  批量 docx → md 转换"
    echo "  文件数: ${#files[@]}"
    echo "========================================="
    echo ""

    for f in "${files[@]}"; do
        if convert_one "$f"; then
            ((count++))
        else
            ((failed++))
        fi
    done

    echo ""
    echo "========================================="
    echo -e "  完成: ${GREEN}$count 个成功${NC}"
    if [[ $failed -gt 0 ]]; then
        echo -e "        ${RED}$failed 个失败${NC}"
    fi
    echo "========================================="
}

main "$@"
