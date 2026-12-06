import unittest,json
from preview_employee import preview

def load(path):
    with open(path,encoding='utf-8') as f: return json.load(f)

class Tests(unittest.TestCase):
    def setUp(self):
        self.r=load('employee-request.example.json')
        self.c=load('configuration.example.json')
    def test_onboarding(self):
        self.assertEqual(len(preview(self.r,self.c)['tasks']),6)
    def test_offboarding(self):
        result=preview(load('offboarding-request.example.json'),self.c)
        self.assertEqual(result['mode'],'review-only')
        self.assertIn('Preserve',result['tasks'][1]['action'])
    def test_unknown_mailbox(self):
        self.r['mailboxes'][0]['mailbox']='unknown@example.invalid'
        with self.assertRaises(ValueError): preview(self.r,self.c)
    def test_invalid_override(self):
        self.r['overrides']['addGroups']=['privileged']
        with self.assertRaises(ValueError): preview(self.r,self.c)
    def test_duplicate_mailbox(self):
        self.r['mailboxes'].append(self.r['mailboxes'][0])
        with self.assertRaises(ValueError): preview(self.r,self.c)
