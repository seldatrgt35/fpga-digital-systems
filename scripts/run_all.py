#!/usr/bin/env python3
"""Compile and run every self-checking HDL testbench in the repository."""

from __future__ import annotations

import argparse
import shutil
import subprocess
import sys
from dataclasses import dataclass
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
BUILD_ROOT = ROOT / ".build"


@dataclass(frozen=True)
class VhdlProject:
    name: str
    directory: Path
    sources: tuple[str, ...]
    testbench: str


@dataclass(frozen=True)
class VerilogProject:
    name: str
    directory: Path
    sources: tuple[str, ...]
    top: str


VHDL_PROJECTS = (
    VhdlProject(
        "configurable-half-adder",
        ROOT / "projects/vhdl/configurable-half-adder",
        ("src/half_adder.vhd", "test/tb_half_adder.vhd"),
        "tb_half_adder",
    ),
    VhdlProject(
        "four-bit-alu",
        ROOT / "projects/vhdl/four-bit-alu",
        ("src/four_bit_alu.vhd", "test/tb_four_bit_alu.vhd"),
        "tb_four_bit_alu",
    ),
    VhdlProject(
        "multi-input-mealy-fsm",
        ROOT / "projects/vhdl/multi-input-mealy-fsm",
        (
            "src/multi_input_mealy_fsm.vhd",
            "test/tb_multi_input_mealy_fsm.vhd",
        ),
        "tb_multi_input_mealy_fsm",
    ),
    VhdlProject(
        "poisson-grid-solver",
        ROOT / "projects/vhdl/poisson-grid-solver",
        (
            "src/poisson_pkg.vhd",
            "src/poisson_cell.vhd",
            "src/poisson_solver.vhd",
            "test/tb_poisson_solver.vhd",
        ),
        "tb_poisson_solver",
    ),
    VhdlProject(
        "sr-latch",
        ROOT / "projects/vhdl/sr-latch",
        ("src/sr_latch.vhd", "test/tb_sr_latch.vhd"),
        "tb_sr_latch",
    ),
    VhdlProject(
        "ripple-carry-adder",
        ROOT / "projects/vhdl/ripple-carry-adder",
        (
            "src/half_adder.vhd",
            "src/full_adder.vhd",
            "src/four_bit_adder.vhd",
            "test/tb_four_bit_adder.vhd",
        ),
        "tb_four_bit_adder",
    ),
    VhdlProject(
        "sequence-detector-fsm",
        ROOT / "projects/vhdl/sequence-detector-fsm",
        (
            "src/sequence_detector_fsm.vhd",
            "test/tb_sequence_detector_fsm.vhd",
        ),
        "tb_sequence_detector_fsm",
    ),
    VhdlProject(
        "parameterized-adder",
        ROOT / "projects/vhdl/parameterized-adder",
        ("src/generic_adder.vhd", "test/tb_generic_adder.vhd"),
        "tb_generic_adder",
    ),
    VhdlProject(
        "average-pulse-unit",
        ROOT / "projects/vhdl/average-pulse-unit",
        (
            "src/workshop_pkg.vhd",
            "src/average_pulse_unit.vhd",
            "test/tb_average_pulse_unit.vhd",
        ),
        "tb_average_pulse_unit",
    ),
    VhdlProject(
        "binary-mealy-fsm",
        ROOT / "projects/vhdl/binary-mealy-fsm",
        ("src/binary_mealy_fsm.vhd", "test/tb_binary_mealy_fsm.vhd"),
        "tb_binary_mealy_fsm",
    ),
    VhdlProject(
        "delta-cycle-pipeline",
        ROOT / "projects/vhdl/delta-cycle-pipeline",
        (
            "src/delta_cycle_pipeline.vhd",
            "test/tb_delta_cycle_pipeline.vhd",
        ),
        "tb_delta_cycle_pipeline",
    ),
)

VERILOG_PROJECTS = (
    VerilogProject(
        "mealy-fsm",
        ROOT / "projects/verilog/mealy-fsm",
        ("src/mealy_fsm.v", "test/tb_mealy_fsm.v"),
        "tb_mealy_fsm",
    ),
)

ALL_PROJECTS = {
    project.name: project for project in (*VHDL_PROJECTS, *VERILOG_PROJECTS)
}


def find_tool(name: str, local_candidates: tuple[Path, ...]) -> str | None:
    """Find a system tool or a repository-local portable installation."""
    system_tool = shutil.which(name)
    if system_tool:
        return system_tool

    for candidate in local_candidates:
        if candidate.is_file():
            return str(candidate)

    return None


def run(command: list[str], cwd: Path) -> None:
    """Run a command and fail immediately when the simulator reports an error."""
    print("+", " ".join(command))
    subprocess.run(command, cwd=cwd, check=True)


def prepare_build_directory(project_name: str, keep_build: bool) -> Path:
    build_directory = BUILD_ROOT / project_name
    if build_directory.exists() and not keep_build:
        shutil.rmtree(build_directory)
    build_directory.mkdir(parents=True, exist_ok=True)
    return build_directory


def run_vhdl(project: VhdlProject, ghdl: str, keep_build: bool) -> None:
    build_directory = prepare_build_directory(project.name, keep_build)
    common_options = ["--std=08", f"--workdir={build_directory}"]

    for relative_source in project.sources:
        run(
            [ghdl, "-a", *common_options, str(project.directory / relative_source)],
            build_directory,
        )

    run([ghdl, "-e", *common_options, project.testbench], build_directory)
    run(
        [
            ghdl,
            "-r",
            *common_options,
            project.testbench,
            "--assert-level=error",
            "--stop-time=2us",
        ],
        build_directory,
    )


def run_verilog(project: VerilogProject, iverilog: str, vvp: str, keep_build: bool) -> None:
    build_directory = prepare_build_directory(project.name, keep_build)
    simulation_file = build_directory / "simulation.vvp"
    source_files = [str(project.directory / source) for source in project.sources]

    run(
        [
            iverilog,
            "-g2012",
            "-s",
            project.top,
            "-o",
            str(simulation_file),
            *source_files,
        ],
        ROOT,
    )
    run([vvp, str(simulation_file)], ROOT)


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--project",
        choices=sorted(ALL_PROJECTS),
        help="Run only one named project.",
    )
    parser.add_argument(
        "--list",
        action="store_true",
        help="List available project names and exit.",
    )
    parser.add_argument(
        "--keep-build",
        action="store_true",
        help="Keep existing simulator build files.",
    )
    return parser.parse_args()


def main() -> int:
    args = parse_args()

    if args.list:
        print("\n".join(sorted(ALL_PROJECTS)))
        return 0

    selected_names = {args.project} if args.project else set(ALL_PROJECTS)
    selected_vhdl = [project for project in VHDL_PROJECTS if project.name in selected_names]
    selected_verilog = [
        project for project in VERILOG_PROJECTS if project.name in selected_names
    ]

    ghdl = (
        find_tool(
            "ghdl",
            (
                ROOT / ".tools/ghdl/bin/ghdl.exe",
                ROOT / ".tools/ghdl/bin/ghdl",
            ),
        )
        if selected_vhdl
        else None
    )
    iverilog = (
        find_tool(
            "iverilog",
            (
                ROOT / ".tools/iverilog/bin/iverilog.exe",
                ROOT / ".tools/iverilog/bin/iverilog",
            ),
        )
        if selected_verilog
        else None
    )
    vvp = (
        find_tool(
            "vvp",
            (
                ROOT / ".tools/iverilog/bin/vvp.exe",
                ROOT / ".tools/iverilog/bin/vvp",
            ),
        )
        if selected_verilog
        else None
    )

    missing_tools = []
    if selected_vhdl and not ghdl:
        missing_tools.append("ghdl")
    if selected_verilog and not iverilog:
        missing_tools.append("iverilog")
    if selected_verilog and not vvp:
        missing_tools.append("vvp")

    if missing_tools:
        print(
            "Missing required simulator tools: " + ", ".join(missing_tools),
            file=sys.stderr,
        )
        return 2

    try:
        for project in selected_vhdl:
            print(f"\n=== {project.name} ===")
            run_vhdl(project, ghdl, args.keep_build)

        for project in selected_verilog:
            print(f"\n=== {project.name} ===")
            run_verilog(project, iverilog, vvp, args.keep_build)
    except subprocess.CalledProcessError as error:
        print(f"\nSimulation failed with exit code {error.returncode}.", file=sys.stderr)
        return error.returncode

    print(f"\nAll {len(selected_names)} selected project(s) passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
