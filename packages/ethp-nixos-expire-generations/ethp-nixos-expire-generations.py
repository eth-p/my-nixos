#!/usr/env/python3
# my-nixos | Copyright (C) 2026 eth-p
# Repository: https://github.com/eth-p/my-nixos
#
# Python script to expire old NixOS generations based on how many versions old
# they are.
# ==============================================================================
import json
import os
import subprocess
from argparse import ArgumentParser
from collections.abc import Callable
from dataclasses import dataclass
from datetime import datetime
from functools import total_ordering
from itertools import islice
from pathlib import Path


@total_ordering
class KernelVersion:
    """
    A parsed and comparable kernel version string.
    """

    major: int
    minor: int
    patch: int
    vendor: str

    def __init__(self, version_str: str):
        [version, vendor] = version_str.split("-", 2)
        self.vendor = vendor

        parts = [int(p) for p in version.split(".")]
        self.major = parts[0]
        self.minor = parts[1]
        self.patch = parts[2]

    def __str__(self) -> str:
        version = f"{self.major}.{self.minor}.{self.patch}"
        return f"{version}-{self.vendor}" if self.vendor else version

    def __repr__(self) -> str:
        return f"KernelVersion('{self!s}')"

    def __lt__(self, other) -> str:
        if self.major < other.major:
            return True
        if self.minor < other.minor:
            return True
        if self.patch < other.patch:
            return True
        return self.vendor < other.vendor

    def __eq__(self, other) -> bool:
        return (
            self.major == other.major
            and self.minor == other.minor
            and self.patch == other.patch
            and self.vendor == other.vendor
        )

    def without(self, vendor: bool = False, patch: bool = False) -> KernelVersion:
        new = KernelVersion.__new__(KernelVersion)
        new.major = self.major
        new.minor = self.minor
        new.patch = self.patch if not patch else 0
        new.vendor = self.vendor if not vendor else ""
        return new


@dataclass
class Generation:
    """A system build generation."""

    generation: int
    date: datetime
    nixosVersion: str
    kernelVersion: KernelVersion
    configurationRevision: str
    specialisations: list[str]
    current: bool

    # Not in JSON model:
    profilePath: Path
    storePath: Path


def get_generations() -> list[Generation]:
    """Uses `nixos-rebuild` to get the list of system generations"""

    def parse(gen: dict[str, any]) -> Generation:
        gen["date"] = datetime.strptime(gen["date"], "%Y-%m-%d %H:%M:%S")
        gen["kernelVersion"] = KernelVersion(gen["kernelVersion"])
        gen["profilePath"] = Path(
            f"/nix/var/nix/profiles/system-{gen['generation']}-link"
        )
        gen["storePath"] = Path(os.readlink(gen["profilePath"]))
        return Generation(**gen)

    proc = subprocess.run(
        ["/run/current-system/sw/bin/nixos-rebuild", "list-generations", "--json"],
        capture_output=True,
        text=True,
        check=True,
    )

    return json.loads(proc.stdout, object_hook=parse)


def partition[T](data: list[T], pred: Callable[[T, T], bool]) -> list[list[T]]:
    """
    Partitions a list into smaller lists using a predicate function.
    If the predicate returns `True`, a new partition will be created
    between the two items.
    """
    if data == []:
        return []
    lists = []
    prev = data[0]
    acc = [prev]
    for item in islice(iter(data), 1, None):
        if pred(prev, item):
            lists.append(acc)
            acc = []
        acc.append(item)
        prev = item
    if acc != []:
        lists.append(acc)
    return lists


def gens_in(
    gens: list[Generation], skip_newest: int, skip_oldest: int = 0
) -> iter[Generation]:
    """
    Returns a subset of Generations in a list, excluding the newest and oldest
    ones.

    Args:
        gens (list[Generation]): The generations.
        skip_newest (int): The number of newer generations to skip.
        skip_oldest (int): The number of older generations to skip.

    Returns:
        iter[Generation]: The remaining generations.
    """
    return islice(
        sorted(gens, key=lambda gen: gen.date, reverse=True),
        skip_newest,  # Skip the newest n
        len(gens) - skip_oldest,  # Skip the oldest m
    )


def main(
    stale_threshold: int,
    stale_generations_kept: int,
    fresh_generations_kept: int,
    dry_run: bool,
):
    # Get information about the current and booted generations.
    booted_system_store_path = Path(os.readlink("/run/booted-system"))
    current_system_store_path = Path(os.readlink("/run/current-system"))

    # Get the generations and partition by their `major.minor` kernel version.
    # (Exclude the current and booted ones)
    gens = get_generations()
    gens.sort(key=lambda x: x.kernelVersion)
    gens_by_ver = partition(
        gens,
        lambda a, b: (
            a.kernelVersion.without(vendor=True, patch=True)
            != b.kernelVersion.without(vendor=True, patch=True)
        ),
    )

    # Split them into fresh and stale buckets of versions.
    fresh_by_vers = gens_by_ver[:stale_threshold]
    stale_by_vers = gens_by_ver[stale_threshold:]

    # Find the oldest generations of each version in the buckets.
    discard_gens = []
    for gens in fresh_by_vers:
        discard_gens.extend(gens_in(gens, skip_newest=fresh_generations_kept))

    for gens in stale_by_vers:
        discard_gens.extend(gens_in(gens, skip_newest=stale_generations_kept))

    # Exclude the booted or current generations.
    def is_protected_generation(gen: Generation) -> bool:
        return (
            gen.current
            or gen.storePath == booted_system_store_path
            or gen.storePath == current_system_store_path
        )

    gens = [g for g in discard_gens if not is_protected_generation(g)]

    # Expire them.
    discard_ids = [gen.generation for gen in discard_gens]
    if discard_ids == []:
        print("No generations to expire!")
        return

    print("Generations to expire:")
    for id in discard_ids:
        print(f" - {id}")

    if dry_run:
        print("(Stopping because of --dry-run)")
        return

    subprocess.run(
        [
            "/run/current-system/sw/bin/nix-env",
            "--profile",
            "/nix/var/nix/profiles/system",
            "--delete-generations",
            *map(str, discard_ids),
        ],
        text=True,
        check=True,
    )


if __name__ == "__main__":
    parser = ArgumentParser()
    parser.add_argument(
        "--stale-threshold",
        required=True,
        type=int,
        help="Threshold between fresh and stale versions",
    )
    parser.add_argument(
        "--stale-generations-kept",
        required=True,
        type=int,
        help="Number of stale generations to keep",
    )
    parser.add_argument(
        "--fresh-generations-kept",
        required=True,
        type=int,
        help="Number of fresh generations to keep",
    )
    parser.add_argument(
        "--dry-run",
        default=False,
        action="store_true",
        help="Perform a dry run",
    )
    args = parser.parse_args()
    main(**vars(args))
