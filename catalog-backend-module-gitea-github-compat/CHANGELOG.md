# Changelog

## 0.1.0-rhdh.1.10.1.4

- Identify the local source repository and directory in the dynamic package.
- Keep the .3 processor unchanged. Only opted-in templates are translated.

## 0.1.0-rhdh.1.10.1.3

- Default opted-in Templates’ `catalog:register` steps using `repoContentsUrl` to the relative `catalogInfoPath: catalog-info.yaml`, preserving the Gitea branch during URL resolution.
- Preserve explicit paths, template expressions, and unrelated registration methods; unmarked direct Gitea Templates remain unchanged.
- Add regression coverage for URL resolution, explicit paths, opt-in behavior, and repeated processing.

## 0.1.0-rhdh.1.10.1.2

- Preserve Backstage expressions byte-for-byte while mapping structured repository hosts.
- Remove GitHub-shaped catalog discovery adaptation and its duplicate provider configuration.
- Limit compatibility to explicitly marked Template entities.

## 0.1.0-rhdh.1.10.1.1

- Initial Stage One compatibility module.
