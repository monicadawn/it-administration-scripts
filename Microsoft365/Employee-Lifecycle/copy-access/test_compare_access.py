import json
import unittest
from pathlib import Path
from compare_access import compare

class Tests(unittest.TestCase):
    def setUp(self):
        root=Path(__file__).parent
        self.source=json.loads((root/'reference.example.json').read_text())
        self.policy=json.loads((root/'policy.example.json').read_text())
    def test_candidates_not_selected(self):
        result=compare(self.source,self.policy)
        self.assertEqual(len(result['candidates']),5)
        self.assertTrue(all(not r['selected'] for r in result['candidates']))
    def test_privileged_excluded(self):
        result=compare(self.source,self.policy)
        self.assertIn('admin',[r['key'] for r in result['excluded']])
        self.assertIn('DEMO-ADMIN-ROLE',[r['key'] for r in result['excluded']])
    def test_unknown_metadata_excluded(self):
        del self.source['groups'][0]['roleAssignable']
        self.assertNotIn('base',[r['key'] for r in compare(self.source,self.policy)['candidates']])
    def test_duplicate(self):
        self.source['groups'].append(self.source['groups'][0])
        with self.assertRaises(ValueError): compare(self.source,self.policy)
    def test_sensitive_mailbox(self):
        self.policy['allowedMailboxRights']['payroll@example.invalid']=['fullAccess']
        self.assertNotIn('payroll@example.invalid',[r['key'] for r in compare(self.source,self.policy)['candidates']])
