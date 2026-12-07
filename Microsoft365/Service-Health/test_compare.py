import unittest
from compare import compare

class Tests(unittest.TestCase):
    def setUp(self):
        self.issue=dict(id='DEMO-1',isResolved=False,status='serviceDegradation')
    def test_new(self):
        self.assertEqual(compare([], [self.issue])['events'][0]['event'],'new')
    def test_unchanged(self):
        self.assertEqual(compare([self.issue],[self.issue])['events'],[])
    def test_resolved(self):
        self.assertEqual(compare([self.issue],[dict(self.issue,isResolved=True)])['events'][0]['event'],'resolved')
    def test_missing(self):
        self.assertEqual(compare([self.issue],[])['missingPreviouslyOpen'],['DEMO-1'])
    def test_duplicate(self):
        with self.assertRaises(ValueError): compare([], [self.issue,self.issue])
