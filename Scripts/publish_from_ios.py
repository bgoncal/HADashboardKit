#!/usr/bin/env python3
"""
Publishes the packages developed in the Home Assistant iOS app's repository to their own repositories.

The app's repository (github.com/home-assistant/iOS, under `Sources/`) is where these packages are
written and tested together with the app. This copies each one to where it is published:

- HAVocabulary, HAIconic and HADesignSystem to repositories of their own, as they are, with the
  local paths between them turned into the published repositories at their versions;
- HAEntityDisplay, HADashboardStrategies, HADashboardRuntime, HADashboardUI and HADashboardPanels into
  this repository (HADashboardKit), as targets beside the parser, with a manifest that names them all.

Each destination is a clone the script commits to, on its current branch, as "Sync with
home-assistant/iOS@<commit>"; nothing is pushed. A file a destination keeps of its own (its licence,
its CI, its README where the package has none) is left as it is.

    Scripts/publish_from_ios.py --ios ~/Projects/claude-worktrees/HomeAssistant-iOS/native-home \\
        --repos ~/Projects/ha-package-repos
"""

import argparse
import re
import shutil
import subprocess
import tempfile
from pathlib import Path

OWNER = 'bgoncal'
KIT = Path(__file__).resolve().parent.parent

# The packages that are repositories of their own, in the order they depend on each other, with the
# version of each that the others ask for.
STANDALONE = {
    'HAVocabulary': '0.1.1',
    'HAIconic': '0.1.0',
    'HADesignSystem': '0.1.3',
}

# The packages that become targets of this repository, in the order they depend on each other.
KIT_TARGETS = ['HAEntityDisplay', 'HADashboardStrategies', 'HADashboardRuntime', 'HADashboardUI', 'HADashboardPanels']

# What a destination keeps of its own, never overwritten nor deleted by a sync.
KEPT = {'.git', '.github', 'LICENSE.md', '.build', '.swiftpm', 'Package.resolved'}
IGNORED = shutil.ignore_patterns('.build', '.swiftpm', 'Package.resolved', 'xcuserdata', '.DS_Store', 'DerivedData')


def run(*arguments, cwd):
    return subprocess.run(arguments, cwd=cwd, check=True, capture_output=True, text=True).stdout.strip()


def published(name):
    return f'.package(url: "https://github.com/{OWNER}/{name}.git", from: "{STANDALONE[name]}")'


def standalone_manifest(manifest):
    """A package's manifest with its local paths to the other packages turned into their repositories."""
    def replace(match):
        name = match.group(1)
        if name not in STANDALONE:
            raise SystemExit(f'{name} is not published on its own, so a standalone package cannot depend on it')
        return published(name)
    return re.sub(r'\.package\(path: "\.\./(\w+)"\)', replace, manifest)


def sync_standalone(ios, name, destination):
    source = ios / 'Sources' / name
    for entry in destination.iterdir():
        if entry.name not in KEPT:
            shutil.rmtree(entry) if entry.is_dir() else entry.unlink()
    for entry in source.iterdir():
        if entry.name in KEPT or entry.name in {'.DS_Store', 'Package.resolved'}:
            continue
        target = destination / entry.name
        if entry.is_dir():
            shutil.copytree(entry, target, ignore=IGNORED)
        else:
            shutil.copy2(entry, target)
    (destination / 'Package.swift').write_text(standalone_manifest((source / 'Package.swift').read_text()))


def kit_demo_project(project):
    """
    A demo's xcodegen project as it is in this repository: the package two folders up is this one, so
    every product of the layers it names comes from HADashboardKit, and the parser is no longer a
    remote package of its own.
    """
    layers = set(KIT_TARGETS) | {'HADashboardKit'}
    lines = project.split('\n')
    out = []
    index = 0
    while index < len(lines):
        line = lines[index]
        key = re.match(r'^  (\w+):$', line)
        # The packages block: the local one becomes this package, the remote parser goes.
        if key and key.group(1) in layers and index + 1 < len(lines) and lines[index + 1].strip().startswith(('path:', 'url:')):
            following = lines[index + 1].strip()
            if following.startswith('path:'):
                out += ['  HADashboardKit:', lines[index + 1]]
                index += 2
            else:
                index += 2
                while index < len(lines) and re.match(r'^    \w+:', lines[index]):
                    index += 1
            continue
        dependency = re.match(r'^(\s+)- package: (\w+)$', line)
        if dependency and dependency.group(2) in layers:
            indent, name = dependency.groups()
            product = re.match(r'^\s+product: (\w+)$', lines[index + 1]) if index + 1 < len(lines) else None
            out += [f'{indent}- package: HADashboardKit', f'{indent}  product: {product.group(1) if product else name}']
            index += 2 if product else 1
            continue
        out.append(line)
        index += 1
    return '\n'.join(out)


def sync_kit_target(ios, name):
    """Copies a package into this repository: its sources, tests and demo under the target's name."""
    source = ios / 'Sources' / name
    for part, target in [('Sources', KIT / 'Sources' / name), ('Tests', KIT / 'Tests' / f'{name}Tests')]:
        shutil.rmtree(target, ignore_errors=True)
        if (source / part).exists():
            shutil.copytree(source / part, target, ignore=IGNORED)
    for demo in (source / 'Examples').glob('*') if (source / 'Examples').exists() else []:
        target = KIT / 'Examples' / demo.name
        shutil.rmtree(target, ignore_errors=True)
        shutil.copytree(demo, target, ignore=IGNORED, dirs_exist_ok=False)
        for generated in target.glob('*.xcodeproj'):
            shutil.rmtree(generated)
        project = target / 'project.yml'
        project.write_text(kit_demo_project(project.read_text()))
        # The demo's project names the package two folders up, which is this repository's root here
        # as it is the package's own there: only the generated project has to be made again.
        subprocess.run(['xcodegen', 'generate', '--quiet'], cwd=target, check=True)
    readme = source / 'README.md'
    if readme.exists():
        docs = KIT / 'Docs'
        docs.mkdir(exist_ok=True)
        shutil.copy2(readme, docs / f'{name}.md')


def commit(destination, ios_commit):
    run('git', 'add', '-A', cwd=destination)
    if not run('git', 'status', '--porcelain', cwd=destination):
        return 'unchanged'
    run('git', '-c', 'commit.gpgsign=false', 'commit', '-q', '-m', f'Sync with home-assistant/iOS@{ios_commit}',
        cwd=destination)
    return run('git', 'rev-parse', '--short', 'HEAD', cwd=destination)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--ios', type=Path, required=True, help="checkout of the iOS app's repository")
    parser.add_argument('--repos', type=Path, required=True, help='folder with a clone of each standalone package')
    parser.add_argument('--only', nargs='*', help='package names to publish, all by default')
    parser.add_argument('--ref', default='HEAD', help='the commit of the iOS repository to publish')
    arguments = parser.parse_args()
    checkout = arguments.ios.expanduser().resolve()
    ios_commit = run('git', 'rev-parse', '--short', arguments.ref, cwd=checkout)
    # What is published is a commit, never the checkout's uncommitted changes.
    snapshot = tempfile.TemporaryDirectory()
    ios = Path(snapshot.name)
    archive = subprocess.run(['git', 'archive', arguments.ref, 'Sources'], cwd=checkout, check=True, capture_output=True)
    subprocess.run(['tar', '-x', '-C', snapshot.name], input=archive.stdout, check=True)
    only = set(arguments.only or list(STANDALONE) + KIT_TARGETS)

    for name in STANDALONE:
        if name in only:
            destination = arguments.repos.expanduser() / name
            sync_standalone(ios, name, destination)
            print(name, commit(destination, ios_commit))
    if only & set(KIT_TARGETS):
        for name in KIT_TARGETS:
            if name in only:
                sync_kit_target(ios, name)
        print('HADashboardKit', commit(KIT, ios_commit))


if __name__ == '__main__':
    main()
