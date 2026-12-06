import json
import unittest
from plan import plan

class Tests(unittest.TestCase):
    def setUp(self):
        with open('request.example.json',encoding='utf-8') as f: self.request=json.load(f)
        with open('role-templates.example.json',encoding='utf-8') as f: self.config=json.load(f)
    def test_onboarding(self):
        result=plan(self.request,self.config)
        self.assertEqual(result['mode'],'review-only')
        self.assertEqual(len(result['tasks']),6)
    def test_offboarding(self):
        self.request['requestType']='Offboarding'
        self.assertIsNone(plan(self.request,self.config)['desiredAccess'])
    def test_invalid_type(self):
        self.request['requestType']='Delete'
        with self.assertRaises(ValueError): plan(self.request,self.config)
    def test_missing_timezone(self):
        self.request['effectiveUtc']='2027-01-01T08:00:00'
        with self.assertRaises(ValueError): plan(self.request,self.config)
    def test_stable_keys(self):
        self.assertEqual(plan(self.request,self.config),plan(self.request,self.config))
