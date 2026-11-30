cargo build --release -p fd-cli
export FD_CORPUS=/path/to/corpus FDBENCH_OUT=/path/to/results
export GHIDRA_INSTALL_DIR=/path/to/ghidra_12.2_PUBLIC JAVA_HOME=/path/to/jdk-25
export FDBENCH_WRAP_GHIDRA="tools/heavy -m 8G" FDBENCH_WRAP_FD="tools/heavy -m 6G"   # or the systemd-run default
R="python3 scripts/bench/run.py"
$R prepare gzdoom openrct2
for n in gzdoom openrct2; do $R fd-bench $n; for k in 1 2 3; do $R fd $n --run $k; done; done
$R --heap 4G ghidra gzdoom --run 2 --threads 1 --sample-first   # run 1: --heap 3G (out of heap)
$R --heap 3G ghidra openrct2 --run 1 --threads 1 --sample-first
$R --heap 4G ghidra openrct2 --run 2 --threads 1 --sample-first
$R fd openttd --run 2                                           # OpenTTD's Ghidra run: BENCHMARK.md's ghidra-4
python3 scripts/bench/msvc_measure.py openttd --fd-run fd-2 --ghidra-run ghidra-4
python3 scripts/bench/msvc_measure.py gzdoom --ghidra-run ghidra-2
python3 scripts/bench/msvc_measure.py openrct2 --ghidra-run ghidra-1
python3 scripts/bench/msvc_report.py --json docs/msvc-measure-results.json   # these tables
python3 scripts/bench/vcall_check.py openttd --fd-run fd-2                    # the 30 sites of each
python3 scripts/bench/vcall_check.py gzdoom; python3 scripts/bench/vcall_check.py openrct2
