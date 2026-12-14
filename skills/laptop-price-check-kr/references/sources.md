# Price sources (Korean market)

What each source is good for, how to read it, and where it misleads. Site layouts change;
when a fetch or parse fails, say so and fall back to web search rather than guessing.

Fetch with a plain desktop browser User-Agent and keep the whole run to about 20 page
fetches. Never log in, message a seller, or submit anything.

## Individual listings (the main evidence)

| Source | URL pattern | What you get | Traps |
|---|---|---|---|
| 중고나라 | `https://web.joongna.com/search/<url-encoded query>` | Server-rendered HTML (no `__NEXT_DATA__`; read the anchors). Product cards are `<a href="/product/<id>">` with title and asking price. The page also shows 평균 / 가장 높은 / 가장 낮은 가격. | The summary stats cover every card the query matched: other storage sizes, Max chips, 삽니다 posts, scam warnings. Never quote them as the market price. |
| 중고나라 listing | `https://web.joongna.com/product/<id>` | Seller's description (battery, cycles, warranty, accessories, scratches). `sortDate` in the page data gives listing age. | Read 3 to 5 of the closest-spec listings; titles leave out what moves the price. Sale state is not reliably exposed: the page header contains a store-wide "판매중" counter, so grepping for it proves nothing. |
| 당근 | `https://www.daangn.com/kr/buy-sell/?search=<query>` | Server-rendered; the embedded `buySellArticles` JSON holds title, price, description, `status` (Ongoing, Reserved, Closed) and `createdAt`. Closed articles are the nearest thing to sold prices in Korea. | Loose matching: most hits are other models, and number matches mislead (digits inside a price can look like a RAM size). Check RAM and storage in the description body. Results are location-scoped, so a niche model can return nothing relevant; spend at most two fetches here. A Closed price is the last asking price before the post closed, not a confirmed sale price; label it that way and prefer recent ones. |
| 번개장터 | `https://m.bunjang.co.kr/search/products?q=<query>` | Large inventory. | The page is client-rendered and the public search API refused plain requests when this skill was written. Use it only through a browser tool or web search results. |

## Price tables and dealers (cross-checks, not the answer)

| Source | Use | Traps |
|---|---|---|
| MacSa `https://macsa.kr/price` | Per-configuration table for Macs: median and range, with a basis label on every row (판매 호가 기준 = asking prices, 맥사 확인값 or 매물 집계 = their own checked data). Also the fastest way to see the neighboring configurations (same size with less RAM, previous generation) when testing a counter-claim. | Asking-based rows run high. Quote the basis label with the number. The page is large (over 1 MB); strip tags and search for the row text ("맥북 Pro <chip> <size>형 <RAM>/<SSD>"). Many rows repeat as 컷칩 and 풀칩 variants with the same numbers. Mac only. |
| Dealer listings: 옥션, G마켓, 롯데ON, 11번가, 중고나라 인증셀러 | Graded (S/A/B) used units with a short warranty. Treat as the ceiling for an individual sale. | Dealer grade names are not standardized. |
| 다나와 `https://prod.danawa.com` | Launch price (출시가) and today's lowest new price for the exact part number. | Blocks plain `curl` (403 on search and product pages). Reach it through web search results or a browser tool if one is available; otherwise fall back to the maker's page or launch news. |
| Apple Korea store `https://www.apple.com/kr/shop/buy-mac/<product>` | Current models and their Korean prices, which cap what anyone pays for an older one. The page is fetchable and embeds prices per configuration. | Web search summaries of successor prices have mixed up variants; read the store page. Older models are not listed there. |
| Windows maker stores (Samsung, LG, Lenovo, ASUS, Dell, HP Korea) | Exact configuration behind a model code, release month, discontinued status, successor price. LG answers plain `curl` at `https://www.lge.co.kr/notebook/<model code in lowercase>`; prices sit in escaped JSON (`obsOriginalPrice`, `obsSellingPrice`) next to sibling models' prices, so tie each price to its `modelName`. | One marketing name covers several CPU, RAM, GPU and panel variants, and sibling codes in one family differ in GPU, SSD, color or bundled OS. Read what each code means on the maker's page. A discontinued product page shows a dated store list price, not the launch street price; label it that way. |

## Reference only

eBay, Back Market and other overseas prices are a different market with different taxes and
warranty terms. Mention them only if the user asks.

## Sold prices

Confirmed sold prices are hard to get in Korea. The closest evidence is 당근 Closed articles
(last asking price before close). When the range rests on asking prices only, say so. A listing
that stays unsold for weeks is evidence its price is above the market.
