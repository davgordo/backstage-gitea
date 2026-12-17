import unittest
from unittest.mock import patch
from urllib.error import HTTPError

import registry


class VerificationTest(unittest.TestCase):
    url = 'https://git.example.org/package.tgz'

    def test_only_missing_archives_can_be_published(self):
        for status in (403, 404, 500):
            error = HTTPError(self.url, status, 'test', {}, None)
            self.addCleanup(error.close)
            with self.subTest(status=status), patch.object(registry, 'urlopen', side_effect=error):
                if status == 404:
                    self.assertFalse(registry.verify(self.url, b'archive'))
                else:
                    with self.assertRaises(HTTPError):
                        registry.verify(self.url, b'archive')

    def test_an_existing_version_must_match_exact_bytes(self):
        with patch.object(registry, 'fetch', return_value=b'original'):
            self.assertTrue(registry.verify(self.url, b'original'))
            with self.assertRaisesRegex(ValueError, 'Immutable version'):
                registry.verify(self.url, b'changed')


if __name__ == '__main__':
    unittest.main()
