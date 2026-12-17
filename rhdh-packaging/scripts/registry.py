"""Verify or publish immutable RHDH tarballs in a Gitea npm registry."""
import argparse
import base64
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import tarfile
from urllib.error import HTTPError
from urllib.request import Request, urlopen

import yaml

ROOT = Path(__file__).resolve().parents[1]
MODULES = ('catalog-backend-module-gitea', 'scaffolder-backend-module-gitea',
           'catalog-backend-module-gitea-github-compat')


def fetch(url):
    try:
        with urlopen(Request(url, headers={'User-Agent': 'cfidp-rhdh-check/1.0'}), timeout=45) as response:
            return response.read()
    except HTTPError as error:
        error.close()
        if error.code == 404:
            return None
        raise


def check_archive(file, name, version, registry):
    with tarfile.open(file, 'r:gz') as archive:
        package = json.load(archive.extractfile('package/package.json'))
        if (package['name'], package['version'], package['publishConfig']['registry']) != (
                name, version, registry):
            raise ValueError(f'Unexpected identity or registry in {file.name}')
        if package['main'] != './dist/index.cjs.js' or not archive.getmember(
                'package/dist/index.cjs.js').isfile():
            raise ValueError(f'Invalid backend entry point in {file.name}')
    return file.read_bytes()


def verify(url, data):
    remote = fetch(url)
    if remote is not None and remote != data:
        raise ValueError(f'Immutable version differs at {url}. Bump the package version.')
    return remote is not None


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('directory', type=Path, help='Output of build-release.sh')
    parser.add_argument('--publish', action='store_true', help='Publish missing versions only')
    args = parser.parse_args()
    host = os.environ.get('GITEA_BASE_URL', 'https://gitea.apps.cluster.lab.nusun.us').rstrip('/')
    scope = os.environ.get('GITEA_NPM_SCOPE', 'nusun')
    if not re.fullmatch(r'https://[\w.-]+(:\d+)?', host) or not re.fullmatch(r'[a-z0-9_-]+', scope):
        parser.error('Expected an HTTPS Gitea origin and lowercase package owner')
    registry = f'{host}/api/packages/{scope}/npm/'
    packages = []
    for module in MODULES:
        version = ('0.1.10-rhdh.1.10.1.1' if module == MODULES[0] else
                   json.loads((ROOT.parent / module / 'package.json').read_text())['version'])
        base = f'plugin-{module}-dynamic'
        name = f'@{scope}/{base}'
        file = args.directory.resolve() / f'{scope}-{base}-{version}.tgz'
        data = check_archive(file, name, version, registry)
        url = f'{registry}%40{scope}%2F{base}/-/{version}/{base}-{version}.tgz'
        exists = verify(url, data)
        if not exists and not args.publish:
            raise ValueError(f'Missing package at {url}')
        packages.append((file, url, data, exists))

    plugins = []
    for file, url, data, exists in packages:
        if not exists:
            subprocess.run(['npm', 'publish', str(file), '--tag=cf-idp', '--access=public',
                            '--ignore-scripts', '--registry=' + registry], cwd=file.parent,
                           check=True)
            if not verify(url, data):
                raise ValueError(f'Published file unavailable at {url}')
        digest = base64.b64encode(hashlib.sha256(data).digest()).decode()
        plugins.append(dict(package=url, integrity='sha256-' + digest, disabled=False))
        print('Verified', file.name, digest)
    manifest = dict(plugins=plugins)
    if args.publish:
        # Emit only after every registry byte matches. Review before replacing the tracked file.
        (args.directory / 'dynamic-plugins.yaml').write_text(
            yaml.safe_dump(manifest, sort_keys=False, width=300))
    elif yaml.safe_load((ROOT / 'dynamic-plugins.yaml').read_text()) != manifest:
        raise ValueError('Tracked dynamic-plugins.yaml differs from the verified registry packages')


if __name__ == '__main__':
    main()
