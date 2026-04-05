#!/bin/bash

# ─── Colors ───────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

DATE=$(date '+%Y-%m-%d %H:%M:%S')

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}   SERVER HEALTH REPORT - $DATE   ${NC}"
echo -e "${BLUE}========================================${NC}"

# ─── CPU Usage ────────────────────────────────────
echo -e "\n${YELLOW}>>> CPU USAGE${NC}"
CPU_USED=$(powershell.exe -Command "Get-WmiObject Win32_Processor | Measure-Object -Property LoadPercentage -Average | Select-Object -ExpandProperty Average" 2>/dev/null | tr -d '\r')
if [ -z "$CPU_USED" ]; then CPU_USED="N/A"; fi
echo -e "CPU Used: ${GREEN}${CPU_USED}%${NC}"

# ─── Memory Usage ─────────────────────────────────
echo -e "\n${YELLOW}>>> MEMORY USAGE${NC}"
MEM_INFO=$(powershell.exe -Command "\$os = Get-WmiObject Win32_OperatingSystem; \$total = [math]::Round(\$os.TotalVisibleMemorySize/1024); \$free = [math]::Round(\$os.FreePhysicalMemory/1024); \$used = \$total - \$free; Write-Output \"\$used \$total \$free\"" 2>/dev/null | tr -d '\r')
USED_MB=$(echo $MEM_INFO | awk '{print $1}')
TOTAL_MB=$(echo $MEM_INFO | awk '{print $2}')
FREE_MB=$(echo $MEM_INFO | awk '{print $3}')
if [ -z "$TOTAL_MB" ]; then
    echo -e "Memory info unavailable"
else
    echo -e "Total: ${TOTAL_MB}MB | Used: ${RED}${USED_MB}MB${NC} | Free: ${GREEN}${FREE_MB}MB${NC}"
fi

# ─── Disk Usage ───────────────────────────────────
echo -e "\n${YELLOW}>>> DISK USAGE${NC}"
df -h | grep -E '^C:|^/dev' | while read line; do
    echo -e "  $line"
done

# ─── Top 5 Processes ──────────────────────────────
echo -e "\n${YELLOW}>>> TOP 5 PROCESSES (by Memory)${NC}"
tasklist 2>/dev/null | sort -k5 -rn | head -5 | awk '{printf "  %-35s Mem: %s KB\n", $1, $5}' 2>/dev/null || echo "  Process info unavailable"

# ─── Save Report ──────────────────────────────────
mkdir -p reports
REPORT_FILE="reports/report_$(date '+%Y%m%d_%H%M%S').txt"

{
    echo "SERVER HEALTH REPORT"
    echo "Date: $DATE"
    echo "================================"
    echo "CPU: ${CPU_USED}%"
    echo "Memory: ${USED_MB}MB used of ${TOTAL_MB}MB"
    echo "Disk:"
    df -h | grep -E '^C:|^/dev'
    echo "================================"
    echo "Top Processes:"
    tasklist 2>/dev/null | sort -k5 -rn | head -5
} > "$REPORT_FILE"

echo -e "\n${GREEN}Report saved: $REPORT_FILE${NC}"
echo -e "${BLUE}========================================${NC}\n"