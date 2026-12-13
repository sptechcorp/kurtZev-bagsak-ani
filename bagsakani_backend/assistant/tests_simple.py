"""
Anita without AI (AI_ASSISTANT_MODE = "simple"): keyword routing, database
lookups and help-page word search. No AI provider may be called.
"""
import json
from pathlib import Path
from unittest import mock

from django.test import override_settings
from rest_framework.test import APIClient
from rest_framework_simplejwt.tokens import AccessToken

from ai_services.language import use_language
from analytics.tests_marketplace import MarketplaceData

from . import router, simple_router

NO_AI = override_settings(AI_ASSISTANT_MODE='simple', GEMINI_API_KEY='', AI_LLM_API_KEY='')


@NO_AI
class SimpleModeTests(MarketplaceData):
    def setUp(self):
        patcher = mock.patch.object(router, '_get_llm', side_effect=AssertionError('no AI calls in simple mode'))
        patcher.start()
        self.addCleanup(patcher.stop)

    def ask(self, message, user=None):
        client = APIClient()
        client.credentials(HTTP_AUTHORIZATION=f'Bearer {AccessToken.for_user(user or self.buyer1)}')
        response = client.post('/api/ai/chat/', {'message': message}, format='json')
        self.assertEqual(response.status_code, 200, response.content)
        return response.json()

    def test_cheapest_tomatoes_lists_listings_cheapest_first_with_cards(self):
        body = self.ask('Cheapest tomatoes')
        self.assertEqual((body['status'], body['intent']), ('answered', 'product_search'))
        lines = body['reply'].splitlines()
        self.assertIn('₱60', lines[1])
        self.assertIn('Dingle Green Farm', lines[1])
        self.assertIn('Passi Harvest Co-op', lines[2])
        self.assertEqual([c['type'] for c in body['cards']], ['product', 'product'])

    def test_filipino_produce_name_is_understood(self):
        body = self.ask('Magkano ang kamatis?')
        self.assertEqual(body['intent'], 'product_search')
        self.assertIn('Tomato', body['reply'])

    def test_category_words_filter_by_category(self):
        body = self.ask('What are the prices of fruits?')
        self.assertIn('Lakatan Banana', body['reply'])
        self.assertNotIn('Tomato', body['reply'])

    def test_who_sells_mangoes_lists_shops(self):
        body = self.ask('Who sells mangoes?')
        self.assertEqual(body['intent'], 'seller_discovery')
        self.assertIn('Calinog Fruits', body['reply'])
        self.assertTrue(body['cards'] and body['cards'][0]['type'] == 'seller')

    def test_nothing_found_says_so(self):
        body = self.ask('Price of durian')
        self.assertIn('couldn\'t find any listings for "durian"', body['reply'])

    def test_where_is_my_order_lists_only_my_orders(self):
        body = self.ask('Where is my order?')
        self.assertEqual(body['intent'], 'my_orders')
        self.assertTrue(body['cards'])
        self.assertTrue(all(c['type'] == 'order' for c in body['cards']))
        self.assertEqual(body['sources'][0]['type'], 'your_account')

    def test_unknown_order_number(self):
        body = self.ask('Where is order BSA-ZZZZ9999?')
        self.assertIn('BSA-ZZZZ9999', body['reply'])

    def test_seller_orders_to_ship(self):
        body = self.ask('Orders I need to ship', user=self.A.user)
        self.assertIn('Orders you need to ship', body['reply'])

    def test_seller_best_sellers(self):
        body = self.ask('My best-selling products', user=self.A.user)
        self.assertEqual(body['intent'], 'marketplace_analytics')
        self.assertIn('Tomato', body['reply'])

    def test_help_question_answers_from_help_pages(self):
        body = self.ask('How do I pay?')
        self.assertEqual(body['intent'], 'help_docs')
        self.assertEqual(body['sources'][0]['type'], 'knowledge_base')
        self.assertIn('cash', body['reply'].lower())

    def test_unrecognised_message_offers_examples(self):
        body = self.ask('hello there')
        self.assertEqual(body['status'], 'clarification')
        self.assertIn('Who sells mangoes?', body['clarification']['options'])

    def test_sample_questions_shown_in_the_app_are_all_answered(self):
        for message in simple_router.BUYER_EXAMPLES['en']:
            with self.subTest(message):
                self.assertEqual(self.ask(message)['status'], 'answered')
        for message in simple_router.SELLER_EXAMPLES['en']:
            with self.subTest(message):
                self.assertEqual(self.ask(message, user=self.A.user)['status'], 'answered')


class ParseTests(MarketplaceData):
    def test_town_and_plurals(self):
        p = simple_router.parse('cheap tomatoes in Barotac Nuevo')
        self.assertEqual((p.town, p.product_words), ('barotac nuevo', ['tomato']))

    def test_both_categories_means_no_category_filter(self):
        self.assertIsNone(simple_router.parse('prices of vegetables and fruits').category)


APP_PROMPTS = {
    'buyer': ['whoSellsMangoesNearMe', 'whatAreTheCheapestTomatoesRight', 'whereIsMyOrder', 'howDoIPay',
              'anyBagsakPresyoDealsToday', 'howDoITrackMyOrder', 'whatFreshProductsAreAvailableToday',
              'whatAreTheCurrentPricesOf', 'whichFarmersAndSellersAreNear', 'whereAreMyOrders',
              'howDoIUseBagsakaniTo'],
    'seller': ['whatAreMyBestSellingProducts', 'whichOfMyProductsAreSelling', 'whichOrdersDoINeedTo',
               'whatWereTheMostSoldVegetables', 'howDoesBagsakPresyoWork', 'howManyFreshnessScansDoI'],
}
ARB_DIR = Path(__file__).resolve().parents[2] / 'lib' / 'l10n'


@NO_AI
class AppSampleQuestionTests(MarketplaceData):
    """Every sample question the app offers (lib/screens/assistant/ai_assistant_screen.dart)
    gets a real answer in all three app languages, not the "try one of these" fallback."""

    def test_app_sample_questions_are_answered_in_every_language(self):
        if not ARB_DIR.is_dir():
            self.skipTest('app translations not in this checkout')
        for lang in ('en', 'fil', 'hil'):
            strings = json.loads((ARB_DIR / f'app_{lang}.arb').read_text(encoding='utf-8'))
            with use_language(lang):
                for role, keys in APP_PROMPTS.items():
                    user = self.A.user if role == 'seller' else self.buyer1
                    for key in keys:
                        with self.subTest(lang=lang, key=key):
                            reply = simple_router.handle_simple(user, strings[key])
                            self.assertEqual(reply.status, 'answered', strings[key])
                            self.assertNotEqual(reply.intent, 'clarify', strings[key])


@NO_AI
class PrivacyTests(MarketplaceData):
    def test_buyer_sees_marketplace_ranking_without_other_sellers_figures(self):
        reply = simple_router.handle_simple(self.buyer1, 'What are the best-selling vegetables on BagsakAni?')
        self.assertEqual(reply.intent, 'marketplace_analytics')
        self.assertNotRegex(reply.reply, r'\d+ orders')
        self.assertIn('only their ranking is shown', reply.reply)

    def test_buyer_cannot_see_shop_orders(self):
        reply = simple_router.handle_simple(self.buyer1, 'Which orders do I need to ship?')
        self.assertNotIn('Orders you need to ship', reply.reply)
