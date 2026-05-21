#!/bin/bash

################################################################################
# VM Health Analyzer Script
# 
# Purpose: Analyzes the health of a virtual machine based on CPU, memory, 
#          and disk space utilization
#
# Thresholds: 
#   - Healthy: All parameters < 60% utilized
#   - Not Healthy: Any parameter >= 60% utilized
#
# Usage:
#   ./vm_health_analyzer.sh              # Basic health status
#   ./vm_health_analyzer.sh explain      # Detailed explanation with status
#
# Target: Ubuntu Virtual Machines
#
################################################################################

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Threshold for health status (in percentage)
THRESHOLD=60

################################################################################
# Function: get_cpu_utilization
# Description: Calculates current CPU utilization percentage
# Returns: CPU utilization as a percentage (0-100)
################################################################################
get_cpu_utilization() {
    # Get CPU usage for the last 1 second
    local cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}' | cut -d'.' -f1)
    echo "$cpu_usage"
}

################################################################################
# Function: get_memory_utilization
# Description: Calculates current memory utilization percentage
# Returns: Memory utilization as a percentage (0-100)
################################################################################
get_memory_utilization() {
    # Get memory usage from /proc/meminfo
    local total_mem=$(grep MemTotal /proc/meminfo | awk '{print $2}')
    local available_mem=$(grep MemAvailable /proc/meminfo | awk '{print $2}')
    local used_mem=$((total_mem - available_mem))
    local memory_usage=$((used_mem * 100 / total_mem))
    echo "$memory_usage"
}

################################################################################
# Function: get_disk_utilization
# Description: Calculates disk utilization percentage for root filesystem
# Returns: Disk utilization as a percentage (0-100)
################################################################################
get_disk_utilization() {
    # Get disk usage for root filesystem
    local disk_usage=$(df -h / | awk 'NR==2 {print $5}' | sed 's/%//')
    echo "$disk_usage"
}

################################################################################
# Function: determine_health_status
# Description: Determines overall VM health based on metrics
# Parameters: $1=cpu_usage, $2=memory_usage, $3=disk_usage
# Returns: "Healthy" or "Not Healthy"
################################################################################
determine_health_status() {
    local cpu=$1
    local memory=$2
    local disk=$3
    
    # Check if any metric exceeds threshold
    if (( cpu >= THRESHOLD )) || (( memory >= THRESHOLD )) || (( disk >= THRESHOLD )); then
        echo "Not Healthy"
    else
        echo "Healthy"
    fi
}

################################################################################
# Function: print_basic_status
# Description: Prints basic health status with metrics
# Parameters: $1=cpu_usage, $2=memory_usage, $3=disk_usage, $4=health_status
################################################################################
print_basic_status() {
    local cpu=$1
    local memory=$2
    local disk=$3
    local health=$4
    
    if [[ "$health" == "Healthy" ]]; then
        echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo -e "${GREEN}VM Status: HEALTHY${NC}"
        echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    else
        echo -e "${RED}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo -e "${RED}VM Status: NOT HEALTHY${NC}"
        echo -e "${RED}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    fi
    
    echo ""
    echo -e "${BLUE}Performance Metrics:${NC}"
    echo -e "  CPU Usage:    ${YELLOW}${cpu}%${NC}"
    echo -e "  Memory Usage: ${YELLOW}${memory}%${NC}"
    echo -e "  Disk Usage:   ${YELLOW}${disk}%${NC}"
    echo ""
}

################################################################################
# Function: print_detailed_explanation
# Description: Prints detailed explanation of health status
# Parameters: $1=cpu_usage, $2=memory_usage, $3=disk_usage, $4=health_status
################################################################################
print_detailed_explanation() {
    local cpu=$1
    local memory=$2
    local disk=$3
    local health=$4
    
    print_basic_status "$cpu" "$memory" "$disk" "$health"
    
    echo -e "${BLUE}Detailed Analysis:${NC}"
    echo ""
    
    # CPU Analysis
    echo -e "  ${BLUE}CPU Utilization:${NC} ${YELLOW}${cpu}%${NC}"
    if (( cpu >= THRESHOLD )); then
        echo -e "    ${RED}✗ WARNING: CPU usage is ${cpu}% (≥ ${THRESHOLD}% threshold)${NC}"
        echo "      Impact: High CPU utilization can indicate:"
        echo "        - Running intensive processes or applications"
        echo "        - Insufficient system resources"
        echo "        - Possible system bottleneck"
    else
        echo -e "    ${GREEN}✓ OK: CPU usage is ${cpu}% (< ${THRESHOLD}% threshold)${NC}"
        echo "      The CPU has adequate headroom for workloads."
    fi
    echo ""
    
    # Memory Analysis
    echo -e "  ${BLUE}Memory Utilization:${NC} ${YELLOW}${memory}%${NC}"
    if (( memory >= THRESHOLD )); then
        echo -e "    ${RED}✗ WARNING: Memory usage is ${memory}% (≥ ${THRESHOLD}% threshold)${NC}"
        echo "      Impact: High memory utilization can indicate:"
        echo "        - Running memory-intensive applications"
        echo "        - Insufficient RAM for current workload"
        echo "        - Potential memory pressure or swapping"
    else
        echo -e "    ${GREEN}✓ OK: Memory usage is ${memory}% (< ${THRESHOLD}% threshold)${NC}"
        echo "      The system has sufficient available memory."
    fi
    echo ""
    
    # Disk Analysis
    echo -e "  ${BLUE}Disk Utilization:${NC} ${YELLOW}${disk}%${NC}"
    if (( disk >= THRESHOLD )); then
        echo -e "    ${RED}✗ WARNING: Disk usage is ${disk}% (≥ ${THRESHOLD}% threshold)${NC}"
        echo "      Impact: High disk utilization can cause:"
        echo "        - Reduced system performance"
        echo "        - Insufficient space for application operations"
        echo "        - Potential system instability"
        echo "      Recommendation: Consider cleaning up files or expanding storage."
    else
        echo -e "    ${GREEN}✓ OK: Disk usage is ${disk}% (< ${THRESHOLD}% threshold)${NC}"
        echo "      Adequate disk space is available for operations."
    fi
    echo ""
    
    # Health Status Explanation
    echo -e "${BLUE}Overall Health Status:${NC}"
    if [[ "$health" == "Healthy" ]]; then
        echo -e "  ${GREEN}VM is HEALTHY${NC}"
        echo "  All system resources are within acceptable thresholds."
        echo "  The virtual machine is operating normally."
    else
        echo -e "  ${RED}VM is NOT HEALTHY${NC}"
        echo "  One or more system resources have exceeded the ${THRESHOLD}% threshold."
        echo "  Immediate investigation and action may be required."
    fi
    echo ""
}

################################################################################
# Main Script Logic
################################################################################

# Display script header
echo ""
echo -e "${BLUE}╔════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║       Virtual Machine Health Analyzer                 ║${NC}"
echo -e "${BLUE}║       Target: Ubuntu Virtual Machines                  ║${NC}"
echo -e "${BLUE}║       Threshold: ${THRESHOLD}% utilization                         ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════╝${NC}"
echo ""

# Collect system metrics
echo -e "${YELLOW}Collecting system metrics...${NC}"
CPU_USAGE=$(get_cpu_utilization)
MEMORY_USAGE=$(get_memory_utilization)
DISK_USAGE=$(get_disk_utilization)

# Validate metrics collection
if [[ -z "$CPU_USAGE" ]] || [[ -z "$MEMORY_USAGE" ]] || [[ -z "$DISK_USAGE" ]]; then
    echo -e "${RED}Error: Failed to collect system metrics${NC}"
    exit 1
fi

# Determine health status
HEALTH_STATUS=$(determine_health_status "$CPU_USAGE" "$MEMORY_USAGE" "$DISK_USAGE")

# Process command line arguments
if [[ "${1,,}" == "explain" ]]; then
    # Display detailed explanation
    print_detailed_explanation "$CPU_USAGE" "$MEMORY_USAGE" "$DISK_USAGE" "$HEALTH_STATUS"
elif [[ -z "$1" ]]; then
    # Display basic status
    print_basic_status "$CPU_USAGE" "$MEMORY_USAGE" "$DISK_USAGE" "$HEALTH_STATUS"
else
    echo -e "${RED}Invalid argument: $1${NC}"
    echo ""
    echo "Usage:"
    echo "  $0              # Display basic health status"
    echo "  $0 explain      # Display detailed explanation of health status"
    echo ""
    exit 1
fi

# Set exit code based on health status
if [[ "$HEALTH_STATUS" == "Healthy" ]]; then
    exit 0
else
    exit 1
fi
