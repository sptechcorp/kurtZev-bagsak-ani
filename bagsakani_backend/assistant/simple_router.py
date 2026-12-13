"""
Anita without AI: answers by plain database lookups and help-page search.

Used when AI_ASSISTANT_MODE is "simple" (the default). No external service
is called:

    message -> TOPIC (keywords, in English, Filipino and Hiligaynon)
            -> LOOKUP (the same approved tools as the AI router, with the
               authenticated user; each enforces its own permissions)
            -> REPLY (fixed wording filled in with the lookup results)

Help questions are answered from the Markdown files in the knowledge-base
documents folder, read from disk and matched by words, so no embeddings or
ingestion are needed. Audience rules are the same as for the AI: sellers'
and admins' documents are only shown to approved sellers and admins.
"""
from __future__ import annotations

import logging
import re
import time
from dataclasses import dataclass
from functools import lru_cache
from pathlib import Path
from typing import Dict, List, Optional, Tuple

from django.conf import settings

from ai_services.language import ENGLISH, FILIPINO, HILIGAYNON, current_language

from . import tools as registry

logger = logging.getLogger(__name__)

# Intent names match assistant.router so stored messages look the same.
HELP_DOCS = 'help_docs'
MARKETPLACE_ANALYTICS = 'marketplace_analytics'
PRODUCT_SEARCH = 'product_search'
SELLER_DISCOVERY = 'seller_discovery'
MY_ORDERS = 'my_orders'
CLARIFY = 'clarify'

# ── Fixed wording ─────────────────────────────────────────────────────────

TEXT = {
    'products_query': {
        ENGLISH: 'Here is what I found for "{q}", cheapest first:',
        FILIPINO: 'Ito ang nakita ko para sa "{q}", mula sa pinakamura:',
        HILIGAYNON: 'Amo ini ang nakita ko para sa "{q}", halin sa pinakabarato:',
    },
    'products_all': {
        ENGLISH: 'Here are products for sale right now, cheapest first:',
        FILIPINO: 'Ito ang mga produktong mabibili ngayon, mula sa pinakamura:',
        HILIGAYNON: 'Amo ini ang mga produkto nga mabakal subong, halin sa pinakabarato:',
    },
    'products_new': {
        ENGLISH: 'Here are the newest products for sale:',
        FILIPINO: 'Ito ang mga pinakabagong produktong mabibili:',
        HILIGAYNON: 'Amo ini ang pinakabag-o nga mga produkto nga mabakal:',
    },
    'products_none_query': {
        ENGLISH: 'I couldn\'t find any listings for "{q}" right now.',
        FILIPINO: 'Wala akong nakitang listing para sa "{q}" ngayon.',
        HILIGAYNON: 'Wala ako sing nakita nga listing para sa "{q}" subong.',
    },
    'products_none': {
        ENGLISH: 'There are no products for sale on BagsakAni right now.',
        FILIPINO: 'Wala pang produktong mabibili sa BagsakAni ngayon.',
        HILIGAYNON: 'Wala pa sing produkto nga mabakal sa BagsakAni subong.',
    },
    'deals': {
        ENGLISH: 'Bagsak Presyo deals right now:',
        FILIPINO: 'Mga Bagsak Presyo deal ngayon:',
        HILIGAYNON: 'Mga Bagsak Presyo deal subong:',
    },
    'deals_none': {
        ENGLISH: 'There are no Bagsak Presyo deals right now.',
        FILIPINO: 'Walang Bagsak Presyo deal ngayon.',
        HILIGAYNON: 'Wala sing Bagsak Presyo deal subong.',
    },
    'product_line': {
        ENGLISH: '• {name}: ₱{price} per {unit} at {shop}{place}{deal}',
        FILIPINO: '• {name}: ₱{price} kada {unit} sa {shop}{place}{deal}',
        HILIGAYNON: '• {name}: ₱{price} kada {unit} sa {shop}{place}{deal}',
    },
    'deal_tag': {ENGLISH: ' (Bagsak Presyo)', FILIPINO: ' (Bagsak Presyo)', HILIGAYNON: ' (Bagsak Presyo)'},
    'sellers_query': {
        ENGLISH: 'Shops that sell "{q}":',
        FILIPINO: 'Mga tindahang nagbebenta ng "{q}":',
        HILIGAYNON: 'Mga tindahan nga nagabaligya sang "{q}":',
    },
    'sellers_all': {
        ENGLISH: 'Shops on BagsakAni:',
        FILIPINO: 'Mga tindahan sa BagsakAni:',
        HILIGAYNON: 'Mga tindahan sa BagsakAni:',
    },
    'sellers_none_query': {
        ENGLISH: 'I couldn\'t find a shop that sells "{q}" right now.',
        FILIPINO: 'Wala akong nakitang tindahang nagbebenta ng "{q}" ngayon.',
        HILIGAYNON: 'Wala ako sing nakita nga tindahan nga nagabaligya sang "{q}" subong.',
    },
    'sellers_none': {
        ENGLISH: 'I couldn\'t find a shop that matches right now.',
        FILIPINO: 'Wala akong nakitang tindahang tugma ngayon.',
        HILIGAYNON: 'Wala ako sing nakita nga tindahan nga nagatupong subong.',
    },
    'open': {ENGLISH: 'open now', FILIPINO: 'bukas ngayon', HILIGAYNON: 'bukas subong'},
    'closed': {ENGLISH: 'closed now', FILIPINO: 'sarado ngayon', HILIGAYNON: 'sirado subong'},
    'delivers': {ENGLISH: 'delivers', FILIPINO: 'nagde-deliver', HILIGAYNON: 'nagadeliver'},
    'rating': {ENGLISH: '{r} stars ({n} reviews)', FILIPINO: '{r} bituin ({n} review)',
               HILIGAYNON: '{r} bituon ({n} review)'},
    'orders': {
        ENGLISH: 'Your latest orders:',
        FILIPINO: 'Ang iyong mga pinakabagong order:',
        HILIGAYNON: 'Ang imo pinakabag-o nga mga order:',
    },
    'orders_none': {
        ENGLISH: 'You don\'t have any orders yet.',
        FILIPINO: 'Wala ka pang order.',
        HILIGAYNON: 'Wala ka pa sing order.',
    },
    'orders_none_status': {
        ENGLISH: 'You don\'t have any orders with that status.',
        FILIPINO: 'Wala kang order na may ganyang status.',
        HILIGAYNON: 'Wala ka sing order nga may amo sina nga status.',
    },
    'order_not_found': {
        ENGLISH: 'I couldn\'t find order {n} on your account.',
        FILIPINO: 'Hindi ko nakita ang order {n} sa iyong account.',
        HILIGAYNON: 'Wala ko makita ang order {n} sa imo account.',
    },
    'order_line': {
        ENGLISH: '• {number}: {status}, ₱{total}, placed {date}',
        FILIPINO: '• {number}: {status}, ₱{total}, inorder noong {date}',
        HILIGAYNON: '• {number}: {status}, ₱{total}, gin-order sang {date}',
    },
    'received': {
        ENGLISH: 'Orders for your shop:',
        FILIPINO: 'Mga order para sa iyong tindahan:',
        HILIGAYNON: 'Mga order para sa imo tindahan:',
    },
    'received_to_ship': {
        ENGLISH: 'Orders you need to ship ({n}):',
        FILIPINO: 'Mga order na kailangan mong ipadala ({n}):',
        HILIGAYNON: 'Mga order nga kinahanglan mo ipadala ({n}):',
    },
    'received_none': {
        ENGLISH: 'Your shop has no orders like that right now.',
        FILIPINO: 'Walang ganyang order ang iyong tindahan ngayon.',
        HILIGAYNON: 'Wala sing amo sina nga order ang imo tindahan subong.',
    },
    'received_line': {
        ENGLISH: '• {number}: {status}, placed {date} ({items})',
        FILIPINO: '• {number}: {status}, inorder noong {date} ({items})',
        HILIGAYNON: '• {number}: {status}, gin-order sang {date} ({items})',
    },
    'not_seller': {
        ENGLISH: 'Shop orders and sales are only for approved sellers.',
        FILIPINO: 'Para lang sa mga aprubadong nagtitinda ang order at benta ng tindahan.',
        HILIGAYNON: 'Para lang sa mga aprobado nga manugbaligya ang order kag baligya sang tindahan.',
    },
    'top_mine': {
        ENGLISH: 'Your best-selling products (completed orders):',
        FILIPINO: 'Ang iyong pinakamabentang produkto (natapos na order):',
        HILIGAYNON: 'Ang imo pinakamabaligya nga produkto (natapos nga order):',
    },
    'top_market': {
        ENGLISH: 'Best-selling products on BagsakAni (completed orders):',
        FILIPINO: 'Pinakamabentang produkto sa BagsakAni (natapos na order):',
        HILIGAYNON: 'Pinakamabaligya nga produkto sa BagsakAni (natapos nga order):',
    },
    'top_none': {
        ENGLISH: 'There are no completed sales yet, so there is no ranking to show.',
        FILIPINO: 'Wala pang natapos na benta, kaya wala pang ranking.',
        HILIGAYNON: 'Wala pa sing natapos nga baligya, gani wala pa sing ranking.',
    },
    'top_line': {
        ENGLISH: '• {name}: {orders} orders',
        FILIPINO: '• {name}: {orders} order',
        HILIGAYNON: '• {name}: {orders} ka order',
    },
    'figures_private': {
        ENGLISH: 'Sales numbers of other sellers\' products are private, so only their ranking is shown.',
        FILIPINO: 'Pribado ang bilang ng benta ng ibang seller, kaya ranking lang ang ipinapakita.',
        HILIGAYNON: 'Pribado ang kadamuon sang baligya sang iban nga seller, gani ranking lang ang ginapakita.',
    },
    'help_none': {
        ENGLISH: 'I couldn\'t find that in the BagsakAni help pages. You can ask about paying, getting your order, '
                 'cancelling, refunds, subscriptions, your account or the freshness scanner.',
        FILIPINO: 'Hindi ko iyan nakita sa help pages ng BagsakAni. Puwede kang magtanong tungkol sa pagbabayad, '
                  'pagkuha ng order, pagkansela, refund, subscription, iyong account o freshness scanner.',
        HILIGAYNON: 'Wala ko ina makita sa help pages sang BagsakAni. Mahimo ka magpamangkot parte sa pagbayad, '
                    'pagkuha sang order, pagkansela, refund, subscription, imo account ukon freshness scanner.',
    },
    'fallback': {
        ENGLISH: 'I can look up products and prices, Bagsak Presyo deals, shops and your orders, and answer '
                 'questions from the help pages. Try one of these:',
        FILIPINO: 'Kaya kong hanapin ang mga produkto at presyo, Bagsak Presyo deal, tindahan at iyong mga order, '
                  'at sagutin ang mga tanong mula sa help pages. Subukan ang isa sa mga ito:',
        HILIGAYNON: 'Masarangan ko pangitaon ang mga produkto kag presyo, Bagsak Presyo deal, tindahan kag imo '
                    'mga order, kag sabton ang mga pamangkot halin sa help pages. Tilawi ang isa sa sini:',
    },
    'error': {
        ENGLISH: 'I couldn\'t look that up right now. Please try again in a moment.',
        FILIPINO: 'Hindi ko iyan mahanap ngayon. Pakisubukan ulit mamaya.',
        HILIGAYNON: 'Indi ko ina mapangita subong. Palihog tilawi liwat sa ulihi.',
    },
    'how_to_use': {
        ENGLISH: 'How to buy on BagsakAni:\n1. Search or browse products on the Home tab.\n2. Open a product and add '
                 'it to your cart.\n3. At checkout, choose meet-up, pickup at the store, or delivery (when the seller '
                 'delivers).\n4. Pay in cash when you receive your order.\n5. Track it under Orders in the bottom bar.',
        FILIPINO: 'Paano bumili sa BagsakAni:\n1. Maghanap o tumingin ng produkto sa Home tab.\n2. Buksan ang produkto '
                  'at idagdag sa cart.\n3. Sa checkout, pumili ng meet-up, pickup sa tindahan, o delivery (kung '
                  'nagde-deliver ang seller).\n4. Magbayad ng cash pagkatanggap ng order.\n5. Subaybayan ito sa Orders '
                  'sa ibabang bar.',
        HILIGAYNON: 'Paano magbakal sa BagsakAni:\n1. Mangita ukon magtan-aw sang produkto sa Home tab.\n2. Buksan ang '
                    'produkto kag idugang sa cart.\n3. Sa checkout, pilia ang meet-up, pickup sa tindahan, ukon '
                    'delivery (kon nagadeliver ang seller).\n4. Magbayad sang cash pag-abot sang imo order.\n5. '
                    'Sundan ini sa Orders sa idalom nga bar.',
    },
    'bagsak_what': {
        ENGLISH: 'Bagsak Presyo is a lower price a seller sets on a product for a while, for example to sell a '
                 'surplus. Products on Bagsak Presyo carry the tag and show how much you save.',
        FILIPINO: 'Ang Bagsak Presyo ay mas mababang presyo na itinakda ng seller sa isang produkto nang pansamantala, '
                  'halimbawa para maubos ang sobrang ani. May tag ang mga produktong naka-Bagsak Presyo at makikita '
                  'kung magkano ang matitipid mo.',
        HILIGAYNON: 'Ang Bagsak Presyo amo ang mas manubo nga presyo nga ginbutang sang seller sa isa ka produkto '
                    'sa malip-ot nga tion, halimbawa para maubos ang sobra nga patubas. May tag ang mga produkto nga '
                    'naka-Bagsak Presyo kag makita kon pila ang matipid mo.',
    },
    'more_in_app': {
        ENGLISH: 'Tap a button below to open one.',
        FILIPINO: 'I-tap ang button sa ibaba para buksan.',
        HILIGAYNON: 'I-tap ang button sa idalom para buksan.',
    },
}

# Sample questions the no-AI mode answers well. The app shows the same ones.
BUYER_EXAMPLES = {
    ENGLISH: ['What are the cheapest tomatoes right now?', 'Any Bagsak Presyo deals today?', 'Who sells mangoes?',
              'Where is my order?', 'How do I pay?'],
    FILIPINO: ['Ano ang pinakamurang kamatis ngayon?', 'May Bagsak Presyo deal ba ngayon?',
               'Sino ang nagbebenta ng mangga?', 'Nasaan na ang order ko?', 'Paano ako magbabayad?'],
    HILIGAYNON: ['Ano ang pinakabarato nga kamatis subong?', 'May Bagsak Presyo deal bala subong?',
                 'Sin-o ang nagabaligya sang paho?', 'Diin na ang akon order?', 'Paano ako magbayad?'],
}
SELLER_EXAMPLES = {
    ENGLISH: ['What are my best-selling products?', 'Which orders do I need to ship?',
              'Any Bagsak Presyo deals today?', 'How does the freshness scanner work?'],
    FILIPINO: ['Ano ang pinakamabenta kong produkto?', 'Aling mga order ang kailangan kong ipadala?',
               'May Bagsak Presyo deal ba ngayon?', 'Paano gumagana ang freshness scanner?'],
    HILIGAYNON: ['Ano ang akon pinakamabaligya nga produkto?', 'Diin nga mga order ang kinahanglan ko ipadala?',
                 'May Bagsak Presyo deal bala subong?', 'Paano nagaobra ang freshness scanner?'],
}


def _t(key: str, **values) -> str:
    table = TEXT[key]
    text = table.get(current_language()) or table[ENGLISH]
    return text.format(**values) if values else text


# ── Words ─────────────────────────────────────────────────────────────────

_WORD = re.compile(r"[a-z0-9ñ]+(?:-[a-z0-9ñ]+)*")
_ORDER_NUMBER = re.compile(r'\b(bsa-[a-z0-9]{4,12})\b', re.I)

STOPWORDS = frozenset((
    'the a an and or of to in on for is are was be how do does did i my me what which who whom can could will '
    'would should with from at by it its this that these those your you we our about there their they has have '
    'any some show find list give get see want need please today now right available near nearby around here '
    'there more most just also all only per much many like look looking where when why buy buying sell selling '
    'sale sold products product item items thing things stuff fresh new newest latest kind kinds type types '
    'current currently usual normal good best '
    'kasalukuyang kasalukuyan sariwang sariwa presko malapit akin akon aking buwan bulan nakaraang nagligad '
    'ngayong para bumili magbakal dumating nag-abot came anong alin aling sinong produkto produktong '
    # Filipino
    'ano ang ng sa mga paano pano ko ba na po si ni kay ito iyan yung nang may mayroon meron gusto kailangan '
    'saan nasaan dito diyan ngayon lahat ako ka mo niya natin namin akin iyong aking nga ay '
    # Hiligaynon
    'sang sing nga ang diin sin-o sino ano subong karon tanan ako ikaw akon imo mo ko kag ukon man lang '
    'bala gid ini ina amo'
).split())

ORDER_WORDS = frozenset('order orders tracking track parcel padala pakete'.split())
HELP_STARTS = ('how ', 'how do', 'how can', 'how to', 'paano', 'pano ', 'papaano', 'why ', 'bakit', 'ngaa',
               'can i', 'pwede', 'puwede', 'what is', 'what are the rules', 'ano ang', 'what happens',
               'what if', 'is it', 'do i need', 'do you', 'kailangan ko ba')
HELP_WORDS = frozenset((
    'pay payment payments bayad magbayad pagbayad gcash cash refund refunds cancel cancellation cancelling '
    'kansela magkansela return returns policy policies rules terms privacy delete account password subscription '
    'subscriptions plan plans pro premium trial fee fees commission scanner scan scans freshness report support '
    'contact help meet meetup meet-up pickup pick-up delivery deliver shipping review reviews rating ratings chat '
    'message messaging location verify verification prohibited allowed banned'
).split())
PRICE_WORDS = frozenset('tag-pila price prices presyo cheap cheaper cheapest mura pinakamura murang barato pinakabarato '
                        'magkano tagpila cost costs'.split())
DEAL_WORDS = frozenset('deal deals discount discounts promo promos bagsak presyo surplus'.split())
SELLER_WORDS = frozenset(('seller sellers farmer farmers shop shops store stores vendor vendors tindahan '
                          'tindero tindera magsasaka mangunguma manugbaligya nagbebenta nagabaligya '
                          'nagtitinda').split())
TOP_WORDS = ('best selling', 'best-selling', 'best seller', 'best sellers', 'bestseller', 'most sold',
             'top selling', 'top products', 'selling well', 'pinakamabenta', 'mabenta', 'pinakamabaligya',
             'mabaligya')
TO_SHIP_PHRASES = ('to ship', 'need to ship', 'ship', 'ipadala', 'i-ship', 'to send', 'need to send',
                   'pending', 'to prepare', 'received orders', 'new orders', 'customer orders', 'orders for my shop',
                   'my shop', 'my store', 'tindahan ko', 'aking tindahan', 'akon tindahan', 'came in')
OPEN_WORDS = frozenset('open bukas'.split())
DELIVER_WORDS = frozenset('deliver delivers delivery nagdedeliver nagadeliver'.split())
GREETING_WORDS = frozenset('hi hello hey helo kumusta musta kamusta maayong good morning afternoon evening thanks '
                           'thank salamat ok okay yes no'.split())
PROBLEM_WORDS = frozenset(('wrong problem issue issues complain complaint report scam cancel cancellation refund '
                           'return damaged spoiled late sira problema reklamo').split())
NEWEST_WORDS = frozenset('fresh new newest latest today available bago pinakabago sariwa sariwang presko'.split())

# Local produce names -> the English word sellers usually list them under.
PRODUCE_ALIASES = {
    'kamatis': 'tomato', 'mangga': 'mango', 'saging': 'banana', 'bigas': 'rice', 'humay': 'rice',
    'sibuyas': 'onion', 'bawang': 'garlic', 'ahos': 'garlic', 'talong': 'eggplant', 'mais': 'corn',
    'itlog': 'egg', 'isda': 'fish', 'manok': 'chicken', 'baboy': 'pork', 'repolyo': 'cabbage',
    'karot': 'carrot', 'patatas': 'potato', 'kamote': 'sweet potato', 'pinya': 'pineapple',
    'pakwan': 'watermelon', 'sili': 'chili', 'luya': 'ginger', 'kalabasa': 'squash', 'sitaw': 'string beans',
    'pipino': 'cucumber', 'paho': 'mango', 'gulay': '', 'utan': '', 'prutas': '', 'bunga': '',
}
CATEGORY_WORDS = {
    'vegetable': 'Vegetables', 'vegetables': 'Vegetables', 'veggies': 'Vegetables', 'gulay': 'Vegetables',
    'utan': 'Vegetables', 'fruit': 'Fruits', 'fruits': 'Fruits', 'prutas': 'Fruits', 'bunga': 'Fruits',
}
TOWNS = ('barotac nuevo', 'san enrique', 'iloilo city', 'anilao', 'banate', 'dingle', 'dueñas', 'duenas',
         'dumangas', 'passi', 'zarraga', 'pototan', 'mina', 'calinog', 'lambunao', 'janiuay', 'leganes',
         'jaro', 'barotac viejo', 'ajuy', 'concepcion', 'sara', 'lemery', 'bingawan', 'badiangan')
STATUS_WORDS = {
    'to pay': 'TO_PAY', 'to ship': 'TO_SHIP', 'to receive': 'TO_RECEIVE', 'shipped': 'TO_RECEIVE',
    'on the way': 'TO_RECEIVE', 'completed': 'COMPLETED', 'delivered': 'COMPLETED', 'received': 'COMPLETED',
    'cancelled': 'CANCELLED', 'canceled': 'CANCELLED', 'preorder': 'PREORDER', 'pre-order': 'PREORDER',
}


def _singular(word: str) -> str:
    if len(word) > 4 and word.endswith('oes'):
        return word[:-2]
    if len(word) > 4 and word.endswith('ies'):
        return word[:-3] + 'y'
    if len(word) > 3 and word.endswith('s') and not word.endswith('ss'):
        return word[:-1]
    return word


@dataclass
class Parsed:
    text: str
    words: List[str]
    town: Optional[str]
    category: Optional[str]
    product_words: List[str]

    def has_any(self, vocabulary) -> bool:
        return any(w in vocabulary for w in self.words)

    def has_phrase(self, phrases) -> bool:
        return any(re.search(r'(?<![a-z0-9ñ])' + re.escape(p) + r'(?![a-z0-9ñ])', self.text) for p in phrases)


def parse(message: str) -> Parsed:
    text = ' '.join(message.lower().split())
    town = next((t for t in TOWNS if re.search(r'(?<![a-z])' + re.escape(t) + r'(?![a-z])', text)), None)
    without_town = text.replace(town, ' ') if town else text
    words = _WORD.findall(text)
    categories = {CATEGORY_WORDS[w] for w in _WORD.findall(without_town) if w in CATEGORY_WORDS}
    category = categories.pop() if len(categories) == 1 else None
    skip = (STOPWORDS | ORDER_WORDS | HELP_WORDS | PRICE_WORDS | DEAL_WORDS | SELLER_WORDS | OPEN_WORDS
            | DELIVER_WORDS | NEWEST_WORDS | set(CATEGORY_WORDS)
            | {'best', 'top', 'well', 'pinakamabenta', 'mabenta', 'pinakamabaligya', 'mabaligya', 'ship',
               'ipadala', 'pending', 'shipped', 'completed', 'cancelled', 'canceled', 'received', 'deliver',
               'kong', 'ko', 'kailangan', 'kinahanglan', 'nasaan', 'diin'})
    product_words = []
    for word in _WORD.findall(without_town):
        if word in skip or _singular(word) in skip or word.isdigit() or len(word) < 3:
            continue
        word = PRODUCE_ALIASES.get(word, word)
        if not word:
            continue
        word = _singular(word)
        if word not in product_words:
            product_words.append(word)
    return Parsed(text=text, words=words, town=town, category=category, product_words=product_words[:3])


# ── Help pages (read from disk, matched by words) ─────────────────────────

@dataclass
class HelpSection:
    title: str
    section: str
    body: str
    audience: str
    is_faq: bool


@lru_cache(maxsize=1)
def _help_sections() -> Tuple[HelpSection, ...]:
    from knowledge_base import chunking, loaders, security
    from knowledge_base.ingestion import AUDIENCE_FOLDERS, documents_root

    root = documents_root()
    sections: List[HelpSection] = []
    if not root.is_dir():
        logger.warning('Help documents folder not found: %s', root)
        return ()
    for folder, audience in AUDIENCE_FOLDERS.items():
        base = root / folder
        if not base.is_dir():
            continue
        for path in sorted(base.rglob('*')):
            if not path.is_file() or path.name.startswith('.'):
                continue
            try:
                security.check_path(path, root)
                file_type = security.file_type_for(path)
                if file_type == 'pdf':
                    continue
                extracted = loaders.extract(path, file_type, path.read_bytes())
            except Exception as exc:  # noqa: BLE001 -- a bad file must not break the assistant
                logger.info('Help search skipped %s: %s', path.name, type(exc).__name__)
                continue
            title = (extracted.front_matter.get('title') or extracted.first_heading
                     or path.stem.replace('-', ' ').title())
            is_faq = 'faq' in path.stem.lower()
            for heading, body in chunking._sections_from_markdown(extracted.text):
                heading = heading.split(' > ', 1)[1] if ' > ' in heading else ('' if heading == title else heading)
                if body.strip():
                    sections.append(HelpSection(title=title, section=heading, body=body.strip(),
                                                audience=audience, is_faq=is_faq))
    return tuple(sections)


_HELP_SYNONYMS = {
    'pay': ('pay', 'payment'), 'payment': ('pay', 'payment'), 'bayad': ('pay', 'payment'),
    'magbayad': ('pay', 'payment'), 'pagbayad': ('pay', 'payment'), 'cash': ('pay', 'cash'),
    'gcash': ('pay', 'gcash'), 'refund': ('refund',), 'refunds': ('refund',),
    'cancel': ('cancel', 'cancellation'), 'kansela': ('cancel', 'cancellation'),
    'magkansela': ('cancel', 'cancellation'), 'kanselahin': ('cancel', 'cancellation'),
    'ikansela': ('cancel', 'cancellation'), 'kanselar': ('cancel', 'cancellation'), 'cancellation': ('cancel', 'cancellation'),
    'deliver': ('delivery', 'deliver'), 'delivery': ('delivery', 'deliver'), 'shipping': ('delivery',),
    'pickup': ('pick', 'pickup', 'meet'), 'meetup': ('meet',), 'meet': ('meet',),
    'work': ('work',), 'works': ('work',), 'gumagana': ('work',), 'nagaobra': ('work',),
    'track': ('track',), 'tracking': ('track',), 'masusubaybayan': ('track',), 'subaybayan': ('track',),
    'susubaybayan': ('track',), 'masundan': ('track',), 'sundan': ('track',), 'magbabayad': ('pay', 'payment'), 'subscription': ('subscription', 'plan'),
    'plan': ('plan', 'subscription'), 'pro': ('pro',), 'premium': ('premium',), 'trial': ('trial',),
    'delete': ('delete', 'deleted'), 'account': ('account',), 'scan': ('scan', 'scanner', 'freshness'),
    'scans': ('scan', 'scanner', 'freshness'), 'scanner': ('scanner', 'freshness'),
    'freshness': ('freshness', 'scanner'), 'fee': ('fee', 'fees'), 'fees': ('fee', 'fees'),
    'commission': ('fee', 'fees', 'commission'), 'privacy': ('privacy',), 'location': ('location',),
    'review': ('review', 'reviews'), 'reviews': ('review', 'reviews'), 'rating': ('rating', 'ratings'),
    'chat': ('chat', 'messaging'), 'message': ('chat', 'messaging'), 'support': ('support', 'contact'),
    'contact': ('contact', 'support'), 'wrong': ('wrong',), 'problem': ('wrong', 'problem'),
    'prohibited': ('prohibited', 'not allowed'), 'allowed': ('allowed',), 'banned': ('prohibited',),
    'order': ('order',), 'orders': ('order',), 'get': ('get',), 'seller': ('seller', 'sellers'),
    'buyer': ('buyer', 'buyers'), 'password': ('password', 'account'), 'verify': ('verification', 'verify'),
}


def _help_words(message: str) -> List[str]:
    words = []
    for word in _WORD.findall(message.lower()):
        for prefix in ('mag-', 'i-', 'pag-'):
            if word.startswith(prefix) and len(word) > len(prefix) + 2:
                word = word[len(prefix):]
        words.append(word)
    return words


def _help_terms(message: str) -> List[str]:
    terms: List[str] = []
    for word in _help_words(message):
        if word in _HELP_SYNONYMS:
            options = _HELP_SYNONYMS[word]
        elif word in STOPWORDS or len(word) < 3 or word in ('bagsakani', 'bagsak', 'ani'):
            continue
        else:
            options = (_singular(word),)
        for option in options:
            if option not in terms:
                terms.append(option)
    return terms[:12]


def _contains(term: str, text: str) -> bool:
    return re.search(r'(?<![a-z0-9ñ])' + re.escape(term) + r'(?:s|es)?(?![a-z0-9ñ])', text) is not None


def search_help(user, message: str) -> Optional[HelpSection]:
    from knowledge_base.retrieval import audiences_for_user

    terms = _help_terms(message)
    if not terms:
        return None
    allowed = audiences_for_user(user)
    asked = {(_HELP_SYNONYMS[w][0] if w in _HELP_SYNONYMS else _singular(w))
             for w in _help_words(message) if w not in STOPWORDS}
    best, best_score = None, 0.0
    for item in _help_sections():
        if item.audience not in allowed:
            continue
        heading = f'{item.title} {item.section}'.lower()
        body = item.body.lower()
        heading_hits = sum(_contains(t, item.section.lower()) for t in terms)
        title_hits = sum(_contains(t, item.title.lower()) for t in terms)
        body_hits = sum(_contains(t, body) for t in terms)
        if not heading_hits and not title_hits and body_hits < 2:
            continue
        score = 3.0 * heading_hits + 1.5 * title_hits + body_hits
        if item.is_faq and heading_hits:
            score += 2.0
        heading_words = {(_HELP_SYNONYMS[w][0] if w in _HELP_SYNONYMS else _singular(w))
                         for w in _WORD.findall(item.section.lower()) if w not in STOPWORDS}
        if heading_words and heading_words == asked:
            score += 4.0  # the question asked is this section's own heading
        score -= len(item.body) / 4000.0  # prefer short, direct sections
        if score > best_score:
            best, best_score = item, score
    return best if best_score >= 2.5 else None


def _help_reply(item: HelpSection) -> str:
    body = re.sub(r'\n{3,}', '\n\n', item.body).strip()
    if len(body) > 900:
        cut = body[:900]
        body = cut[:cut.rfind('\n')] if '\n' in cut[400:] else cut.rsplit(' ', 1)[0] + '…'
    return body


# ── Router ────────────────────────────────────────────────────────────────

def _money(value) -> str:
    text = str(value or '0')
    return text[:-3] if text.endswith('.00') else text


def _run(name: str, user, arguments: Dict) -> Dict:
    return registry.run(name, user, arguments)


def _route_entry(name: str, result: Dict) -> Dict:
    tool = registry.TOOLS.get(name)
    return {'tool': name, 'category': tool.category if tool else '', 'ok': bool(result.get('ok')),
            'data_status': result.get('data_status'), 'error': (result.get('error') or {}).get('code')}


def _product_cards(items) -> List[Dict]:
    return [{'type': 'product', 'id': i['product_id']} for i in items[:6]]


def _is_help_question(p: Parsed) -> bool:
    if p.has_phrase(('how much', 'magkano', 'tagpila')):
        return False
    if p.has_any(PROBLEM_WORDS):
        return True
    return p.text.startswith(HELP_STARTS) or p.has_phrase(('how do i', 'how can i', 'how to', 'paano', 'pano'))


def _products(user, p: Parsed, deals=False, newest=False):
    from .router import AssistantReply

    base = {'limit': 5, 'in_stock_only': True, 'sort': 'newest' if newest else 'price_low'}
    if deals:
        base['bagsak_only'] = True
    if p.category:
        base['category'] = p.category
    if p.town:
        base['municipality'] = p.town
    tries = []
    if p.product_words:
        tries.append(' '.join(p.product_words))
        if len(p.product_words) > 1:
            tries += p.product_words
    else:
        tries.append(None)
    result, query, route = None, None, []
    for query in tries:
        args = dict(base, **({'query': query} if query else {}))
        result = _run('search_products', user, args)
        route.append(_route_entry('search_products', result))
        if not result.get('ok') or result.get('items'):
            break
    if not result.get('ok'):
        return AssistantReply(status='answered', reply=_t('error'), intent=PRODUCT_SEARCH, route=route)
    items = result.get('items') or []
    shown = query or (p.category or '')
    if not items:
        if deals:
            reply = _t('deals_none')
        elif shown:
            reply = _t('products_none_query', q=shown + (f', {p.town.title()}' if p.town else ''))
        else:
            reply = _t('products_none')
        return AssistantReply(status='answered', reply=reply, intent=PRODUCT_SEARCH, route=route)
    if deals:
        head = _t('deals')
    elif shown:
        head = _t('products_query', q=shown)
    else:
        head = _t('products_new') if newest else _t('products_all')
    lines = [head]
    for item in items:
        place = f' ({item["location"]})' if item.get('location') else ''
        deal = _t('deal_tag') if 'bagsak' in str(item.get('price_rule') or '').lower() else ''
        lines.append(_t('product_line', name=item['name'], price=_money(item['price_now']), unit=item['unit'],
                        shop=item['shop_name'], place=place, deal=deal))
    lines.append(_t('more_in_app'))
    return AssistantReply(status='answered', reply='\n'.join(lines), intent=PRODUCT_SEARCH, route=route,
                          cards=_product_cards(items),
                          sources=[{'type': 'marketplace_data', 'tool': 'search_products',
                                    'as_of': result.get('as_of'), 'scope': result.get('scope')}],
                          data=[{'tool': 'search_products', 'category': registry.PRODUCT_SEARCH,
                                 'result': result}])


def _sellers(user, p: Parsed):
    from .router import AssistantReply

    args = {'limit': 5}
    produce = ' '.join(p.product_words[:1]) if p.product_words else None
    if produce:
        args['produce'] = produce
    if p.town:
        args['municipality'] = p.town
    if p.has_any(DELIVER_WORDS):
        args['delivers'] = True
    if p.has_any(OPEN_WORDS):
        args['open_now'] = True
    result = _run('find_sellers', user, args)
    route = [_route_entry('find_sellers', result)]
    if not result.get('ok'):
        return AssistantReply(status='answered', reply=_t('error'), intent=SELLER_DISCOVERY, route=route)
    items = result.get('items') or []
    if not items:
        reply = _t('sellers_none_query', q=produce) if produce else _t('sellers_none')
        return AssistantReply(status='answered', reply=reply, intent=SELLER_DISCOVERY, route=route)
    lines = [_t('sellers_query', q=produce) if produce else _t('sellers_all')]
    for s in items:
        bits = [_t('open') if s.get('open_now') else _t('closed')]
        if s.get('delivers'):
            bits.append(_t('delivers'))
        if s.get('review_count'):
            bits.append(_t('rating', r=s.get('average_rating'), n=s.get('review_count')))
        place = f' ({s["barangay"]})' if s.get('barangay') else ''
        lines.append(f'• {s["shop_name"]}{place}: ' + ', '.join(str(b) for b in bits))
    lines.append(_t('more_in_app'))
    return AssistantReply(status='answered', reply='\n'.join(lines), intent=SELLER_DISCOVERY, route=route,
                          cards=[{'type': 'seller', 'id': s['seller_id']} for s in items[:6]],
                          sources=[{'type': 'marketplace_data', 'tool': 'find_sellers',
                                    'as_of': result.get('as_of'), 'scope': result.get('scope')}],
                          data=[{'tool': 'find_sellers', 'category': registry.SELLER_DISCOVERY, 'result': result}])


def _status_from(p: Parsed) -> Optional[str]:
    for phrase, status in STATUS_WORDS.items():
        if p.has_phrase((phrase,)):
            return status
    return None


def _my_orders(user, p: Parsed, order_number: Optional[str] = None):
    from .router import AssistantReply

    args = {'limit': 5}
    status = _status_from(p)
    if order_number:
        args['order_number'] = order_number.upper()
    elif status:
        args['status'] = status
    result = _run('my_orders', user, args)
    route = [_route_entry('my_orders', result)]
    if not result.get('ok'):
        return AssistantReply(status='answered', reply=_t('error'), intent=MY_ORDERS, route=route)
    items = result.get('items') or []
    if not items:
        if order_number:
            reply = _t('order_not_found', n=order_number.upper())
        else:
            reply = _t('orders_none_status') if status else _t('orders_none')
        return AssistantReply(status='answered', reply=reply, intent=MY_ORDERS, route=route)
    lines = [_t('orders')]
    for o in items:
        lines.append(_t('order_line', number=o['order_number'], status=o['status_label'],
                        total=_money(o.get('total_amount')), date=o['placed_on']))
        if o.get('tracking_number'):
            lines[-1] += f' · {o["tracking_number"]}'
    lines.append(_t('more_in_app'))
    return AssistantReply(status='answered', reply='\n'.join(lines), intent=MY_ORDERS, route=route,
                          cards=[{'type': 'order', 'id': o['order_id']} for o in items[:6]],
                          sources=[{'type': 'your_account', 'tool': 'my_orders', 'as_of': result.get('as_of'),
                                    'scope': result.get('scope')}],
                          data=[{'tool': 'my_orders', 'category': registry.MY_ORDERS, 'result': result}])


def _received_orders(user, p: Parsed):
    from .router import AssistantReply

    status = _status_from(p)
    if status is None and p.has_phrase(('to ship', 'need to ship', 'ship', 'ipadala', 'i-ship', 'to send',
                                        'pending', 'to prepare', 'new orders')):
        status = 'TO_SHIP'
    args = {'limit': 5, **({'status': status} if status else {})}
    result = _run('my_received_orders', user, args)
    route = [_route_entry('my_received_orders', result)]
    if not result.get('ok'):
        code = (result.get('error') or {}).get('code')
        reply = _t('not_seller') if code == 'PERMISSION_DENIED' else _t('error')
        return AssistantReply(status='answered', reply=reply, intent=MY_ORDERS, route=route)
    items = result.get('items') or []
    if not items:
        return AssistantReply(status='answered', reply=_t('received_none'), intent=MY_ORDERS, route=route)
    if status == 'TO_SHIP':
        head = _t('received_to_ship', n=(result.get('counts_by_status') or {}).get('TO_SHIP', len(items)))
    else:
        head = _t('received')
    lines = [head]
    for o in items:
        names = ', '.join(f'{i["product_name"]} × {_money(i["quantity"])} {i["unit"]}' for i in o['items'][:3])
        lines.append(_t('received_line', number=o['order_number'], status=o['status_label'], date=o['placed_on'],
                        items=names))
    return AssistantReply(status='answered', reply='\n'.join(lines), intent=MY_ORDERS, route=route,
                          cards=[{'type': 'order', 'id': o['order_id']} for o in items[:6]],
                          sources=[{'type': 'your_account', 'tool': 'my_received_orders',
                                    'as_of': result.get('as_of'), 'scope': result.get('scope')}],
                          data=[{'tool': 'my_received_orders', 'category': registry.MY_ORDERS, 'result': result}])


def _top_products(user, p: Parsed, own: bool):
    from .router import AssistantReply

    name = 'my_store_top_products' if own else 'marketplace_top_products'
    args = {'metric': 'orders', 'limit': 5}
    if p.category:
        args['category'] = p.category
    result = _run(name, user, args)
    route = [_route_entry(name, result)]
    if not result.get('ok'):
        code = (result.get('error') or {}).get('code')
        reply = _t('not_seller') if code == 'PERMISSION_DENIED' else _t('error')
        return AssistantReply(status='answered', reply=reply, intent=MARKETPLACE_ANALYTICS, route=route)
    items = ((result.get('result') or {}).get('items')) or []
    if not items:
        return AssistantReply(status='answered', reply=_t('top_none'), intent=MARKETPLACE_ANALYTICS, route=route)
    lines = [_t('top_mine') if own else _t('top_market')]
    hidden = False
    for item in items:
        name = item.get('product_name')
        if not own and item.get('shop_name'):
            name = f'{name} ({item["shop_name"]})'
        if item.get('figures_hidden') or item.get('completed_orders') is None:
            hidden = True
            lines.append(f'• {name}')
        else:
            lines.append(_t('top_line', name=name, orders=item['completed_orders']))
    if hidden:
        lines.append(_t('figures_private'))
    return AssistantReply(status='answered', reply='\n'.join(lines), intent=MARKETPLACE_ANALYTICS, route=route,
                          sources=[{'type': 'marketplace_data', 'tool': name, 'as_of': result.get('as_of'),
                                    'scope': (result.get('result') or {}).get('scope')}])


def _help(user, message: str):
    from .router import AssistantReply

    item = search_help(user, message)
    if item is None:
        return None
    return AssistantReply(status='answered', reply=_help_reply(item), intent=HELP_DOCS,
                          route=[{'tool': 'help_docs', 'category': registry.RAG, 'ok': True,
                                  'data_status': 'complete', 'error': None}],
                          sources=[{'type': 'knowledge_base', 'title': item.title, 'section': item.section}])


def _fallback(user):
    from .router import AssistantReply

    examples = SELLER_EXAMPLES if registry._is_approved_seller(user) else BUYER_EXAMPLES
    options = examples.get(current_language()) or examples[ENGLISH]
    question = _t('fallback')
    return AssistantReply(status='clarification', reply=question, intent=CLARIFY,
                          clarification={'question': question, 'options': list(options)[:4]})


def handle_simple(user, message: str, history=None):
    """Answers one message without any AI provider. `message` is already cleaned by the router."""
    from .router import AssistantReply

    started = time.monotonic()
    p = parse(message)
    seller = registry._is_approved_seller(user)

    def done(reply: AssistantReply) -> AssistantReply:
        reply.elapsed_ms = int((time.monotonic() - started) * 1000)
        logger.info('Assistant (no AI) len=%s intent=%s status=%s tools=%s %sms', len(message), reply.intent,
                    reply.status, [r['tool'] for r in reply.route], reply.elapsed_ms)
        return reply

    number = _ORDER_NUMBER.search(message)
    if number:
        return done(_my_orders(user, p, order_number=number.group(1)))

    if p.has_phrase(('how do i use', 'how to use', 'how can i use', 'how do i buy', 'how to buy', 'how can i buy',
                     'paano gamitin', 'paano gumamit', 'paano bumili', 'paano mamili', 'paano magbakal',
                     'paano gamiton')):
        from .router import AssistantReply
        return done(AssistantReply(status='answered', reply=_t('how_to_use'), intent=HELP_DOCS))

    if p.has_phrase(('bagsak presyo', 'bagsak')) and p.has_phrase(('what is', 'what does', 'ano ang', 'ano ba',
                                                                   'how does', 'paano', 'meaning', 'mean')):
        from .router import AssistantReply
        return done(AssistantReply(status='answered', reply=_t('bagsak_what'), intent=HELP_DOCS))

    if _is_help_question(p) and not p.has_phrase(TOP_WORDS):
        reply = _help(user, message)
        if reply is None and p.has_any(PROBLEM_WORDS):
            reply = _help(user, 'Something is wrong with my order. What do I do?')
        if reply is not None:
            return done(reply)

    if p.has_phrase(TOP_WORDS):
        own = seller and p.has_phrase(('my', 'ko', 'kong', 'akon', 'aking', 'shop', 'store'))
        return done(_top_products(user, p, own=bool(own)))

    if seller and (p.has_any(ORDER_WORDS) or p.has_phrase(('ipadala',))) and p.has_phrase(TO_SHIP_PHRASES):
        return done(_received_orders(user, p))

    if p.has_any(ORDER_WORDS) and not p.has_any(PRICE_WORDS):
        return done(_my_orders(user, p))

    if p.has_any(DEAL_WORDS) and (p.has_phrase(('bagsak presyo', 'deal', 'deals', 'discount', 'promo', 'surplus'))):
        return done(_products(user, p, deals=True))

    if p.has_any(SELLER_WORDS) or p.has_phrase(('who sells', 'sino ang nagbebenta', 'sin-o ang nagabaligya')):
        return done(_sellers(user, p))

    if p.has_any(PRICE_WORDS) or p.category:
        return done(_products(user, p))

    if p.product_words and not p.has_any(HELP_WORDS) and not p.has_any(GREETING_WORDS):
        # Bare words like "tomato": a product search. Longer messages only answer
        # this way when something matches; otherwise the help pages get a try.
        reply = _products(user, p)
        if reply.cards or len(p.words) <= 3:
            return done(reply)

    if p.has_any(NEWEST_WORDS) or p.has_phrase(('what is available', 'available today', 'for sale')):
        return done(_products(user, p, newest=True))

    reply = _help(user, message)
    if reply is not None:
        return done(reply)
    return done(_fallback(user))


def mode() -> str:
    value = str(getattr(settings, 'AI_ASSISTANT_MODE', 'simple') or 'simple').strip().lower()
    return value if value in ('simple', 'ai') else 'simple'
