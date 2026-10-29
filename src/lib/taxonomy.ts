// Static taxonomy — matches Supabase (19 departments, 250 categories)
// Hardcoded, no database calls. Client-side rendered.

export interface TaxonomyNode {
  name: string;
  slug: string;
  count: number;
  children: TaxonomyNode[];
}

export const taxonomy: TaxonomyNode[] = [
  {
    "name": "Accessories",
    "slug": "accessories",
    "count": 199,
    "children": [
      {
        "name": "Accessories for Kids & Babies",
        "slug": "accessories-for-kids-babies",
        "count": 0,
        "children": []
      },
      {
        "name": "All accessories",
        "slug": "all-accessories",
        "count": 1,
        "children": []
      },
      {
        "name": "Bags",
        "slug": "bags",
        "count": 120,
        "children": [
          {
            "name": "Backpacks",
            "slug": "backpacks",
            "count": 4,
            "children": []
          },
          {
            "name": "Drawstring bags",
            "slug": "drawstring-bags",
            "count": 1,
            "children": []
          },
          {
            "name": "Duffle bags",
            "slug": "duffle-bags",
            "count": 1,
            "children": []
          },
          {
            "name": "Fanny packs",
            "slug": "fanny-packs",
            "count": 3,
            "children": []
          },
          {
            "name": "Handbags",
            "slug": "handbags",
            "count": 1,
            "children": []
          },
          {
            "name": "Tote bags",
            "slug": "tote-bags",
            "count": 9,
            "children": []
          }
        ]
      },
      {
        "name": "Caps & Hats",
        "slug": "caps-hats",
        "count": 4,
        "children": []
      },
      {
        "name": "Face masks",
        "slug": "face-masks",
        "count": 1,
        "children": []
      },
      {
        "name": "Footwear",
        "slug": "footwear",
        "count": 18,
        "children": [
          {
            "name": "Flip flops",
            "slug": "flip-flops",
            "count": 2,
            "children": []
          },
          {
            "name": "Shoes",
            "slug": "shoes",
            "count": 10,
            "children": []
          },
          {
            "name": "Socks",
            "slug": "socks",
            "count": 6,
            "children": []
          }
        ]
      },
      {
        "name": "Hair accessories",
        "slug": "hair-accessories",
        "count": 3,
        "children": []
      },
      {
        "name": "Headwear",
        "slug": "headwear",
        "count": 11,
        "children": [
          {
            "name": "Beanies",
            "slug": "beanies",
            "count": 11,
            "children": []
          },
          {
            "name": "Caps",
            "slug": "caps",
            "count": 0,
            "children": []
          },
          {
            "name": "Dad hats",
            "slug": "dad-hats",
            "count": 0,
            "children": []
          }
        ]
      },
      {
        "name": "Patches",
        "slug": "patches",
        "count": 1,
        "children": []
      },
      {
        "name": "Pet",
        "slug": "pet",
        "count": 5,
        "children": [
          {
            "name": "ID tags",
            "slug": "id-tags",
            "count": 0,
            "children": []
          }
        ]
      },
      {
        "name": "Pins",
        "slug": "pins",
        "count": 1,
        "children": []
      },
      {
        "name": "Sentimental",
        "slug": "sentimental",
        "count": 1,
        "children": [
          {
            "name": "Bracelets",
            "slug": "bracelets",
            "count": 0,
            "children": []
          },
          {
            "name": "Engraved Charms",
            "slug": "engraved-charms",
            "count": 0,
            "children": []
          },
          {
            "name": "Lockets",
            "slug": "lockets",
            "count": 0,
            "children": []
          },
          {
            "name": "Necklaces",
            "slug": "necklaces",
            "count": 0,
            "children": []
          }
        ]
      },
      {
        "name": "Socks",
        "slug": "socks",
        "count": 1,
        "children": []
      },
      {
        "name": "Sports accessories",
        "slug": "sports-accessories",
        "count": 2,
        "children": []
      },
      {
        "name": "Tech accessories",
        "slug": "tech-accessories",
        "count": 15,
        "children": [
          {
            "name": "Earphone cases",
            "slug": "earphone-cases",
            "count": 2,
            "children": []
          },
          {
            "name": "Laptop cases",
            "slug": "laptop-cases",
            "count": 1,
            "children": []
          },
          {
            "name": "Mouse pads",
            "slug": "mouse-pads",
            "count": 4,
            "children": []
          },
          {
            "name": "Phone cases",
            "slug": "phone-cases",
            "count": 8,
            "children": []
          }
        ]
      }
    ]
  },
  {
    "name": "Apparel",
    "slug": "apparel",
    "count": 10620,
    "children": [
      {
        "name": "Apparel for Babies",
        "slug": "apparel-for-babies",
        "count": 17,
        "children": []
      },
      {
        "name": "Bottoms",
        "slug": "bottoms",
        "count": 33,
        "children": []
      },
      {
        "name": "Dresses",
        "slug": "dresses",
        "count": 8,
        "children": []
      },
      {
        "name": "Hats",
        "slug": "hats",
        "count": 1469,
        "children": [
          {
            "name": "All hats",
            "slug": "all-hats",
            "count": 46,
            "children": [
              {
                "name": "5-panel hats",
                "slug": "5-panel-hats",
                "count": 2,
                "children": []
              },
              {
                "name": "Beanies",
                "slug": "beanies",
                "count": 0,
                "children": []
              },
              {
                "name": "Bucket hats",
                "slug": "bucket-hats",
                "count": 6,
                "children": []
              },
              {
                "name": "Dad hats / baseball caps",
                "slug": "dad-hats-baseball-caps",
                "count": 22,
                "children": []
              },
              {
                "name": "Mesh hats",
                "slug": "mesh-hats",
                "count": 1,
                "children": []
              },
              {
                "name": "Snapbacks",
                "slug": "snapbacks",
                "count": 6,
                "children": []
              },
              {
                "name": "Trucker hats",
                "slug": "trucker-hats",
                "count": 6,
                "children": []
              },
              {
                "name": "Visors",
                "slug": "visors",
                "count": 1,
                "children": []
              }
            ]
          }
        ]
      },
      {
        "name": "Hoodies & Sweatshirts",
        "slug": "hoodies-sweatshirts",
        "count": 40,
        "children": []
      },
      {
        "name": "Kids",
        "slug": "kids",
        "count": 7948,
        "children": [
          {
            "name": "Bottoms",
            "slug": "bottoms",
            "count": 2,
            "children": []
          },
          {
            "name": "Hats",
            "slug": "hats",
            "count": 106,
            "children": []
          },
          {
            "name": "Hoodies",
            "slug": "hoodies",
            "count": 2716,
            "children": []
          },
          {
            "name": "Swimwear",
            "slug": "swimwear",
            "count": 2,
            "children": []
          },
          {
            "name": "T-Shirts",
            "slug": "t-shirts",
            "count": 5117,
            "children": []
          },
          {
            "name": "Tops",
            "slug": "tops",
            "count": 0,
            "children": []
          }
        ]
      },
      {
        "name": "Men",
        "slug": "men",
        "count": 633,
        "children": [
          {
            "name": "Bottoms",
            "slug": "bottoms",
            "count": 2,
            "children": []
          },
          {
            "name": "Hats",
            "slug": "hats",
            "count": 0,
            "children": []
          },
          {
            "name": "Hoodies",
            "slug": "hoodies",
            "count": 605,
            "children": []
          },
          {
            "name": "Outerwear",
            "slug": "outerwear",
            "count": 3,
            "children": []
          },
          {
            "name": "Swimwear",
            "slug": "swimwear",
            "count": 1,
            "children": []
          },
          {
            "name": "T-Shirts",
            "slug": "t-shirts",
            "count": 22,
            "children": []
          }
        ]
      },
      {
        "name": "Outerwear",
        "slug": "outerwear",
        "count": 53,
        "children": [
          {
            "name": "Hoodies",
            "slug": "hoodies",
            "count": 27,
            "children": []
          },
          {
            "name": "Sweatshirts",
            "slug": "sweatshirts",
            "count": 16,
            "children": []
          }
        ]
      },
      {
        "name": "Swimwear",
        "slug": "swimwear",
        "count": 12,
        "children": []
      },
      {
        "name": "T-Shirts & Polo Shirts",
        "slug": "t-shirts-polo-shirts",
        "count": 84,
        "children": []
      },
      {
        "name": "Tops",
        "slug": "tops",
        "count": 4,
        "children": [
          {
            "name": "Graphic tees",
            "slug": "graphic-tees",
            "count": 0,
            "children": []
          },
          {
            "name": "Premium Tees",
            "slug": "premium-tees",
            "count": 0,
            "children": []
          },
          {
            "name": "Pullover hoodies",
            "slug": "pullover-hoodies",
            "count": 0,
            "children": []
          }
        ]
      },
      {
        "name": "Women",
        "slug": "women",
        "count": 319,
        "children": [
          {
            "name": "Bottoms",
            "slug": "bottoms",
            "count": 3,
            "children": []
          },
          {
            "name": "Dresses",
            "slug": "dresses",
            "count": 0,
            "children": []
          },
          {
            "name": "Hats",
            "slug": "hats",
            "count": 0,
            "children": []
          },
          {
            "name": "Hoodies",
            "slug": "hoodies",
            "count": 287,
            "children": []
          },
          {
            "name": "Outerwear",
            "slug": "outerwear",
            "count": 2,
            "children": []
          },
          {
            "name": "Swimwear",
            "slug": "swimwear",
            "count": 0,
            "children": []
          },
          {
            "name": "T-Shirts",
            "slug": "t-shirts",
            "count": 26,
            "children": []
          },
          {
            "name": "Tops",
            "slug": "tops",
            "count": 1,
            "children": []
          }
        ]
      },
      {
        "name": "Zip Jackets & Outwear",
        "slug": "zip-jackets-outwear",
        "count": 0,
        "children": []
      }
    ]
  },
  {
    "name": "Books & magazines",
    "slug": "books-magazines",
    "count": 14,
    "children": [
      {
        "name": "Hardcover",
        "slug": "hardcover",
        "count": 0,
        "children": []
      },
      {
        "name": "Lay Flat Photo book",
        "slug": "lay-flat-photo-book",
        "count": 0,
        "children": []
      },
      {
        "name": "Magazines",
        "slug": "magazines",
        "count": 0,
        "children": []
      },
      {
        "name": "Softcover",
        "slug": "softcover",
        "count": 0,
        "children": []
      }
    ]
  },
  {
    "name": "Business & commercial",
    "slug": "business-commercial",
    "count": 362,
    "children": []
  },
  {
    "name": "Cards & stationery",
    "slug": "cards-stationery",
    "count": 12,
    "children": []
  },
  {
    "name": "Celebrations",
    "slug": "celebrations",
    "count": 872,
    "children": [
      {
        "name": "Gift Packaging",
        "slug": "gift-packaging",
        "count": 872,
        "children": [
          {
            "name": "Cards",
            "slug": "cards",
            "count": 863,
            "children": []
          },
          {
            "name": "Gift Wrap",
            "slug": "gift-wrap",
            "count": 0,
            "children": []
          },
          {
            "name": "Gift insert sets",
            "slug": "gift-insert-sets",
            "count": 0,
            "children": []
          },
          {
            "name": "Message Inserts",
            "slug": "message-inserts",
            "count": 0,
            "children": []
          }
        ]
      }
    ]
  },
  {
    "name": "Digital & Memory",
    "slug": "digital-memory",
    "count": 0,
    "children": [
      {
        "name": "Digital Keepsakes",
        "slug": "digital-keepsakes",
        "count": 0,
        "children": [
          {
            "name": "Memory Prompts",
            "slug": "memory-prompts",
            "count": 0,
            "children": []
          },
          {
            "name": "Story collections",
            "slug": "story-collections",
            "count": 0,
            "children": []
          }
        ]
      },
      {
        "name": "Memory Links",
        "slug": "memory-links",
        "count": 0,
        "children": [
          {
            "name": "NFC stickers",
            "slug": "nfc-stickers",
            "count": 0,
            "children": []
          },
          {
            "name": "Prompt decks",
            "slug": "prompt-decks",
            "count": 0,
            "children": []
          },
          {
            "name": "QR & NFC cards",
            "slug": "qr-nfc-cards",
            "count": 0,
            "children": []
          }
        ]
      }
    ]
  },
  {
    "name": "Drinkware",
    "slug": "drinkware",
    "count": 87,
    "children": [
      {
        "name": "Glassware",
        "slug": "glassware",
        "count": 21,
        "children": [
          {
            "name": "Pint glasses",
            "slug": "pint-glasses",
            "count": 0,
            "children": []
          }
        ]
      },
      {
        "name": "Mugs",
        "slug": "mugs",
        "count": 40,
        "children": [
          {
            "name": "Ceramic mugs",
            "slug": "ceramic-mugs",
            "count": 0,
            "children": []
          },
          {
            "name": "Travel Mugs",
            "slug": "travel-mugs",
            "count": 0,
            "children": []
          }
        ]
      },
      {
        "name": "Tumblers",
        "slug": "tumblers",
        "count": 23,
        "children": [
          {
            "name": "Bottles",
            "slug": "bottles",
            "count": 0,
            "children": []
          },
          {
            "name": "Insulated tumblers",
            "slug": "insulated-tumblers",
            "count": 0,
            "children": []
          },
          {
            "name": "Water bottles",
            "slug": "water-bottles",
            "count": 3,
            "children": []
          }
        ]
      }
    ]
  },
  {
    "name": "Furniture & Storage",
    "slug": "furniture-storage",
    "count": 0,
    "children": [
      {
        "name": "Small Home Goods",
        "slug": "small-home-goods",
        "count": 0,
        "children": [
          {
            "name": "Organizers",
            "slug": "organizers",
            "count": 0,
            "children": []
          },
          {
            "name": "Shelves",
            "slug": "shelves",
            "count": 0,
            "children": []
          }
        ]
      }
    ]
  },
  {
    "name": "Games & Puzzles",
    "slug": "games-puzzles",
    "count": 6,
    "children": [
      {
        "name": "Puzzles & Cards",
        "slug": "puzzles-cards",
        "count": 4,
        "children": [
          {
            "name": "Jigsaw puzzles",
            "slug": "jigsaw-puzzles",
            "count": 0,
            "children": []
          }
        ]
      }
    ]
  },
  {
    "name": "Home & Living",
    "slug": "home-living",
    "count": 215,
    "children": [
      {
        "name": "All home & living products",
        "slug": "all-home-living-products",
        "count": 7,
        "children": []
      },
      {
        "name": "Aprons",
        "slug": "aprons",
        "count": 14,
        "children": []
      },
      {
        "name": "Bathroom",
        "slug": "bathroom",
        "count": 8,
        "children": []
      },
      {
        "name": "Bedding",
        "slug": "bedding",
        "count": 12,
        "children": []
      },
      {
        "name": "Christmas",
        "slug": "christmas",
        "count": 0,
        "children": []
      },
      {
        "name": "Christmas Decoration & Gifts",
        "slug": "christmas-decoration-gifts",
        "count": 8,
        "children": []
      },
      {
        "name": "Collections",
        "slug": "collections",
        "count": 0,
        "children": [
          {
            "name": "Back to school",
            "slug": "back-to-school",
            "count": 0,
            "children": []
          },
          {
            "name": "Beachwear",
            "slug": "beachwear",
            "count": 0,
            "children": []
          },
          {
            "name": "Gifts",
            "slug": "gifts",
            "count": 0,
            "children": []
          },
          {
            "name": "Grow a fashion brand",
            "slug": "grow-a-fashion-brand",
            "count": 0,
            "children": []
          },
          {
            "name": "Halloween",
            "slug": "halloween",
            "count": 0,
            "children": []
          },
          {
            "name": "Holiday Season",
            "slug": "holiday-season",
            "count": 0,
            "children": []
          },
          {
            "name": "Made in EU",
            "slug": "made-in-eu",
            "count": 0,
            "children": []
          },
          {
            "name": "Matching Sets",
            "slug": "matching-sets",
            "count": 0,
            "children": []
          },
          {
            "name": "New Apparel Variants",
            "slug": "new-apparel-variants",
            "count": 0,
            "children": []
          },
          {
            "name": "Sportswear",
            "slug": "sportswear",
            "count": 0,
            "children": []
          },
          {
            "name": "Streetwear",
            "slug": "streetwear",
            "count": 0,
            "children": []
          },
          {
            "name": "Style Trends",
            "slug": "style-trends",
            "count": 0,
            "children": []
          }
        ]
      },
      {
        "name": "Cuddle Toys",
        "slug": "cuddle-toys",
        "count": 0,
        "children": []
      },
      {
        "name": "Cushions & Pillows",
        "slug": "cushions-pillows",
        "count": 7,
        "children": []
      },
      {
        "name": "Drinkware & coasters",
        "slug": "drinkware-coasters",
        "count": 21,
        "children": [
          {
            "name": "Coasters",
            "slug": "coasters",
            "count": 1,
            "children": []
          },
          {
            "name": "Glassware",
            "slug": "glassware",
            "count": 3,
            "children": []
          },
          {
            "name": "Mugs",
            "slug": "mugs",
            "count": 8,
            "children": []
          },
          {
            "name": "Tumblers",
            "slug": "tumblers",
            "count": 6,
            "children": []
          },
          {
            "name": "Water bottles",
            "slug": "water-bottles",
            "count": 0,
            "children": []
          }
        ]
      },
      {
        "name": "D\u00e9cor",
        "slug": "d-cor",
        "count": 3,
        "children": [
          {
            "name": "Clocks",
            "slug": "clocks",
            "count": 0,
            "children": []
          },
          {
            "name": "Framed prints",
            "slug": "framed-prints",
            "count": 0,
            "children": []
          },
          {
            "name": "Frames",
            "slug": "frames",
            "count": 0,
            "children": []
          },
          {
            "name": "Ornaments",
            "slug": "ornaments",
            "count": 0,
            "children": []
          },
          {
            "name": "Poster prints",
            "slug": "poster-prints",
            "count": 0,
            "children": []
          },
          {
            "name": "Signs",
            "slug": "signs",
            "count": 0,
            "children": []
          },
          {
            "name": "Wall Art",
            "slug": "wall-art",
            "count": 0,
            "children": []
          }
        ]
      },
      {
        "name": "Home Textiles",
        "slug": "home-textiles",
        "count": 9,
        "children": []
      },
      {
        "name": "Home decor",
        "slug": "home-decor",
        "count": 46,
        "children": [
          {
            "name": "Blankets",
            "slug": "blankets",
            "count": 6,
            "children": []
          },
          {
            "name": "Candles",
            "slug": "candles",
            "count": 0,
            "children": []
          },
          {
            "name": "Flags & signs",
            "slug": "flags-signs",
            "count": 2,
            "children": []
          },
          {
            "name": "Holiday decor",
            "slug": "holiday-decor",
            "count": 13,
            "children": []
          },
          {
            "name": "Magnets",
            "slug": "magnets",
            "count": 2,
            "children": []
          },
          {
            "name": "Pillows & pillow cases",
            "slug": "pillows-pillow-cases",
            "count": 7,
            "children": []
          },
          {
            "name": "Tableware",
            "slug": "tableware",
            "count": 2,
            "children": []
          }
        ]
      },
      {
        "name": "Kitchen & Dining",
        "slug": "kitchen-dining",
        "count": 17,
        "children": [
          {
            "name": "Cutting boards",
            "slug": "cutting-boards",
            "count": 0,
            "children": []
          },
          {
            "name": "Placemat sets",
            "slug": "placemat-sets",
            "count": 0,
            "children": []
          }
        ]
      },
      {
        "name": "Mugs & Drinkware",
        "slug": "mugs-drinkware",
        "count": 0,
        "children": []
      },
      {
        "name": "Pet products",
        "slug": "pet-products",
        "count": 8,
        "children": []
      },
      {
        "name": "Pets",
        "slug": "pets",
        "count": 0,
        "children": []
      },
      {
        "name": "Poster & Wallart",
        "slug": "poster-wallart",
        "count": 0,
        "children": []
      },
      {
        "name": "Rugs & Blankets",
        "slug": "rugs-blankets",
        "count": 0,
        "children": []
      },
      {
        "name": "Stationery",
        "slug": "stationery",
        "count": 9,
        "children": [
          {
            "name": "Books",
            "slug": "books",
            "count": 0,
            "children": []
          },
          {
            "name": "Greeting cards",
            "slug": "greeting-cards",
            "count": 1,
            "children": []
          },
          {
            "name": "Postcards",
            "slug": "postcards",
            "count": 1,
            "children": []
          },
          {
            "name": "Stickers",
            "slug": "stickers",
            "count": 5,
            "children": []
          }
        ]
      },
      {
        "name": "Sticker & Magnets",
        "slug": "sticker-magnets",
        "count": 0,
        "children": []
      },
      {
        "name": "Tabletops",
        "slug": "tabletops",
        "count": 0,
        "children": []
      },
      {
        "name": "Textiles",
        "slug": "textiles",
        "count": 21,
        "children": [
          {
            "name": "Pillows",
            "slug": "pillows",
            "count": 0,
            "children": []
          },
          {
            "name": "Tea towels",
            "slug": "tea-towels",
            "count": 0,
            "children": []
          },
          {
            "name": "Throw blankets",
            "slug": "throw-blankets",
            "count": 0,
            "children": []
          },
          {
            "name": "Woven throws",
            "slug": "woven-throws",
            "count": 0,
            "children": []
          }
        ]
      },
      {
        "name": "Towels",
        "slug": "towels",
        "count": 2,
        "children": []
      },
      {
        "name": "Toys & games",
        "slug": "toys-games",
        "count": 3,
        "children": []
      },
      {
        "name": "Wall art",
        "slug": "wall-art",
        "count": 20,
        "children": [
          {
            "name": "Canvas prints",
            "slug": "canvas-prints",
            "count": 3,
            "children": []
          },
          {
            "name": "Framed posters",
            "slug": "framed-posters",
            "count": 6,
            "children": []
          },
          {
            "name": "Metal prints",
            "slug": "metal-prints",
            "count": 1,
            "children": []
          },
          {
            "name": "Posters",
            "slug": "posters",
            "count": 5,
            "children": []
          }
        ]
      }
    ]
  },
  {
    "name": "Keepsakes",
    "slug": "keepsakes",
    "count": 3,
    "children": [
      {
        "name": "Bundles",
        "slug": "bundles",
        "count": 1,
        "children": [
          {
            "name": "Tee + mug + cap",
            "slug": "tee-mug-cap",
            "count": 0,
            "children": []
          },
          {
            "name": "Themed Kits",
            "slug": "themed-kits",
            "count": 0,
            "children": []
          }
        ]
      },
      {
        "name": "Memory Gifts",
        "slug": "memory-gifts",
        "count": 1,
        "children": [
          {
            "name": "Journals",
            "slug": "journals",
            "count": 0,
            "children": []
          },
          {
            "name": "Keychains",
            "slug": "keychains",
            "count": 0,
            "children": []
          },
          {
            "name": "Memory boxes",
            "slug": "memory-boxes",
            "count": 0,
            "children": []
          },
          {
            "name": "Photo Albums",
            "slug": "photo-albums",
            "count": 0,
            "children": []
          }
        ]
      }
    ]
  },
  {
    "name": "Office & Desk",
    "slug": "office-desk",
    "count": 69,
    "children": [
      {
        "name": "Desk Gifts",
        "slug": "desk-gifts",
        "count": 69,
        "children": [
          {
            "name": "Calendars",
            "slug": "calendars",
            "count": 26,
            "children": []
          },
          {
            "name": "Journals",
            "slug": "journals",
            "count": 0,
            "children": []
          },
          {
            "name": "Notebooks",
            "slug": "notebooks",
            "count": 19,
            "children": []
          },
          {
            "name": "Notecard sets",
            "slug": "notecard-sets",
            "count": 0,
            "children": []
          },
          {
            "name": "Pens",
            "slug": "pens",
            "count": 0,
            "children": []
          }
        ]
      }
    ]
  },
  {
    "name": "Prints & posters",
    "slug": "prints-posters",
    "count": 2062,
    "children": [
      {
        "name": "Art prints",
        "slug": "art-prints",
        "count": 1345,
        "children": []
      },
      {
        "name": "Photo prints",
        "slug": "photo-prints",
        "count": 0,
        "children": []
      },
      {
        "name": "Poster hangers",
        "slug": "poster-hangers",
        "count": 1,
        "children": []
      },
      {
        "name": "Posters",
        "slug": "posters",
        "count": 716,
        "children": []
      }
    ]
  },
  {
    "name": "Relationships",
    "slug": "relationships",
    "count": 0,
    "children": [
      {
        "name": "Caregiver",
        "slug": "caregiver",
        "count": 0,
        "children": []
      },
      {
        "name": "Chosen family",
        "slug": "chosen-family",
        "count": 0,
        "children": []
      },
      {
        "name": "Godparent",
        "slug": "godparent",
        "count": 0,
        "children": []
      },
      {
        "name": "Kin Keeper",
        "slug": "kin-keeper",
        "count": 0,
        "children": []
      },
      {
        "name": "Mentor",
        "slug": "mentor",
        "count": 0,
        "children": []
      },
      {
        "name": "Sister-Friend",
        "slug": "sister-friend",
        "count": 0,
        "children": []
      },
      {
        "name": "Ride or Die",
        "slug": "ride-or-die",
        "count": 0,
        "children": []
      },
      {
        "name": "Work Bestie",
        "slug": "work-bestie",
        "count": 0,
        "children": []
      }
    ]
  },
  {
    "name": "Technology",
    "slug": "technology",
    "count": 3,
    "children": [
      {
        "name": "Gaming",
        "slug": "gaming",
        "count": 0,
        "children": []
      },
      {
        "name": "Laptop & computer Cases",
        "slug": "laptop-computer-cases",
        "count": 1,
        "children": []
      },
      {
        "name": "Phone cases",
        "slug": "phone-cases",
        "count": 1,
        "children": []
      },
      {
        "name": "Tablet Cases",
        "slug": "tablet-cases",
        "count": 0,
        "children": []
      },
      {
        "name": "Watch Straps",
        "slug": "watch-straps",
        "count": 0,
        "children": []
      }
    ]
  },
  {
    "name": "UnSaid Holidays",
    "slug": "unsaid-holidays",
    "count": 0,
    "children": [
      {
        "name": "All UnSaid Holidays",
        "slug": "all-unsaid-holidays",
        "count": 0,
        "children": []
      },
      {
        "name": "Day Ones",
        "slug": "day-ones",
        "count": 0,
        "children": []
      },
      {
        "name": "Family by Choice",
        "slug": "family-by-choice",
        "count": 0,
        "children": []
      },
      {
        "name": "Just Because",
        "slug": "just-because",
        "count": 0,
        "children": []
      },
      {
        "name": "Kin Keeper Month",
        "slug": "kin-keeper-month",
        "count": 0,
        "children": []
      }
    ]
  },
  {
    "name": "Wall Art",
    "slug": "wall-art",
    "count": 5315,
    "children": [
      {
        "name": "Acrylic prints",
        "slug": "acrylic-prints",
        "count": 3,
        "children": []
      },
      {
        "name": "Canvas",
        "slug": "canvas",
        "count": 14,
        "children": []
      },
      {
        "name": "Display Prints",
        "slug": "display-prints",
        "count": 4,
        "children": []
      },
      {
        "name": "Framed prints",
        "slug": "framed-prints",
        "count": 5205,
        "children": []
      },
      {
        "name": "Metal Prints",
        "slug": "metal-prints",
        "count": 8,
        "children": []
      },
      {
        "name": "Photo Tiles",
        "slug": "photo-tiles",
        "count": 0,
        "children": []
      },
      {
        "name": "Wooden Prints",
        "slug": "wooden-prints",
        "count": 0,
        "children": []
      }
    ]
  },
  {
    "name": "Wellness",
    "slug": "wellness",
    "count": 5,
    "children": [
      {
        "name": "Self-Care",
        "slug": "self-care",
        "count": 5,
        "children": [
          {
            "name": "Candles",
            "slug": "candles",
            "count": 3,
            "children": []
          },
          {
            "name": "Jar candles",
            "slug": "jar-candles",
            "count": 0,
            "children": []
          },
          {
            "name": "Room sprays",
            "slug": "room-sprays",
            "count": 0,
            "children": []
          },
          {
            "name": "Spa Sets",
            "slug": "spa-sets",
            "count": 0,
            "children": []
          }
        ]
      }
    ]
  }
];

export function findCategoryByPath(slugs: string[]): { node: TaxonomyNode; ancestors: TaxonomyNode[] } | null {
  let nodes = taxonomy;
  let found: TaxonomyNode | null = null;
  const ancestors: TaxonomyNode[] = [];
  for (const slug of slugs) {
    found = nodes.find(n => n.slug === slug);
    if (!found) return null;
    ancestors.push(found);
    nodes = found.children;
  }
  return found ? { node: found, ancestors: ancestors.slice(0, -1) } : null;
}

export function getChildren(node: TaxonomyNode): TaxonomyNode[] {
  return node.children || [];
}

export function getTopDepartments(): TaxonomyNode[] {
  return taxonomy;
}
