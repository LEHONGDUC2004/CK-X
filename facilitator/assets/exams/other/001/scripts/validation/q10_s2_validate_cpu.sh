#!/bin/bash
# Validate script for Question 10, Step 2: Check if CPU limit is set correctly

docker inspect limited-resources &> /dev/null
if [ $? -ne 0 ]; then
  echo "❌ Container 'limited-resources' does not exist"
  exit 1
fi

# NanoCpus is in billionths of a CPU: 0.5 CPU = 500000000 (integer math: the jumphost has no bc)
nano_cpus=$(docker inspect --format='{{.HostConfig.NanoCpus}}' limited-resources)
# --cpu-quota/--cpu-period leave NanoCpus at 0 (period defaults to 100000)
if [ "${nano_cpus:-0}" -eq 0 ]; then
  read -r quota period <<< "$(docker inspect --format='{{.HostConfig.CpuQuota}} {{.HostConfig.CpuPeriod}}' limited-resources)"
  [ "${period:-0}" -gt 0 ] || period=100000
  nano_cpus=$(( ${quota:-0} * 1000000000 / period ))
fi
cpus=$(awk -v n="${nano_cpus:-0}" 'BEGIN { printf "%.2f", n / 1e9 }')
if [ "${nano_cpus:-0}" -ge 490000000 ] && [ "${nano_cpus:-0}" -le 510000000 ]; then
  echo "✅ Container CPU limit is set correctly: $cpus CPUs"
  exit 0
else
  echo "❌ Container CPU limit is not set to 0.5 CPUs: $cpus CPUs"
  exit 1
fi
