from django.test import SimpleTestCase


class CatalogTests(SimpleTestCase):
    def test_catalog_returns_demo_event(self):
        response = self.client.get("/events/")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["events"][0]["name"], "Marketing Workshop")

    def test_catalog_rejects_post(self):
        self.assertEqual(self.client.post("/events/").status_code, 405)
