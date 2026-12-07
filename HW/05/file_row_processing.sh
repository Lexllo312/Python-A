#!/usr/bin/env bash
# 从 rows.txt 读取行号，提取 mobydick.txt 中对应的行，并保存处理结果。
set -euo pipefail

input_text=mobydick.txt
rows_file=rows.txt
output_file=post_processing_file.txt

if [[ ! -f "$input_text" ]]; then
    echo "错误：找不到输入文件 $input_text" >&2
    exit 1
fi
if [[ ! -f "$rows_file" ]]; then
    echo "错误：找不到行号文件 $rows_file" >&2
    exit 1
fi

total_lines=$(wc -l < "$input_text")
processed=0
: > "$output_file"

while IFS= read -r line_number || [[ -n "$line_number" ]]; do
    if [[ -z "$line_number" ]]; then
        continue
    fi
    if ! [[ "$line_number" =~ ^[0-9]+$ ]]; then
        echo "错误：行号必须是正整数，实际为 '$line_number'" >&2
        exit 1
    fi
    if (( line_number < 1 || line_number > total_lines )); then
        echo "错误：行号 $line_number 超出范围 1..$total_lines" >&2
        exit 1
    fi

    line=$(sed -n "${line_number}p" "$input_text")
    printf '第 %s 行：%s\n' "$line_number" "$line"
    printf '%s\n' "$line" >> "$output_file"
    processed=$((processed + 1))
done < "$rows_file"

printf '共处理 %d 行。\n' "$processed"
printf '共处理 %d 行。\n' "$processed" >> "$output_file"
