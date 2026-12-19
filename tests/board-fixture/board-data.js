window.BOARD = {
  "updated": "2026-12-19T10:42:00",
  "game": "Lantern Keeper",
  "now": { "command": "design-loop", "step": "Session loop", "text": "Asking how a night ends." },
  "sketch": {
    "title": "Core loop",
    "svg": "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 320 200\" width=\"320\" height=\"200\" font-family=\"sans-serif\" font-size=\"11\"><script>alert(1)</script><circle cx=\"160\" cy=\"100\" r=\"90\" fill=\"none\" stroke=\"#bbb\"/><circle cx=\"160\" cy=\"100\" r=\"60\" fill=\"none\" stroke=\"#2a6fdb\" stroke-width=\"2\"/><circle cx=\"160\" cy=\"100\" r=\"28\" fill=\"#eee\" stroke=\"#999\"/><text x=\"160\" y=\"104\" text-anchor=\"middle\">Light</text><text x=\"160\" y=\"36\" text-anchor=\"middle\" fill=\"#2a6fdb\">Night: TBD turns</text><text x=\"160\" y=\"8\" text-anchor=\"middle\" dy=\"4\">Season</text><text x=\"160\" y=\"192\" text-anchor=\"middle\" fill=\"#888\">Assumed: one night per session</text></svg>",
    "caption": "Assumed: 12 turns per night."
  },
  "decide": [
    { "question": "How does a night end?", "status": "Unresolved",
      "options": [
        { "label": "At dawn", "note": "Fixed 12 turns. Easy to plan around.", "recommended": true,
          "svg": "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 160 40\" width=\"160\" height=\"40\" font-family=\"sans-serif\" font-size=\"10\"><rect x=\"4\" y=\"14\" width=\"152\" height=\"12\" fill=\"#eee\" stroke=\"#999\"/><rect x=\"4\" y=\"14\" width=\"60\" height=\"12\" fill=\"#2a6fdb\"/><text x=\"4\" y=\"10\">Dusk</text><text x=\"156\" y=\"38\" text-anchor=\"end\">Dawn (12)</text></svg>" },
        { "label": "When fog covers the map", "note": "Variable length. <b>\"quotes\" & ampersands</b>",
          "svg": "<svg viewBox=\"0 0 160 40\" width=\"160\" height=\"40\" font-family=\"sans-serif\" font-size=\"10\"><rect x=\"4\" y=\"14\" width=\"152\" height=\"12\" fill=\"#eee\" stroke=\"#999\"/><rect x=\"92\" y=\"14\" width=\"64\" height=\"12\" fill=\"#bbb\"/><text x=\"156\" y=\"38\" text-anchor=\"end\">Fog: TBD</text></svg>" }
      ],
      "chosen": null },
    { "question": "Can the keeper carry two oil cans?", "status": "Leaning yes",
      "options": [
        { "label": "One can", "note": "More trips up the tower." },
        { "label": "Two cans", "note": "Slower on the stairs.", "recommended": true }
      ],
      "chosen": null }
  ],
  "stages": [
    { "name": "1. Concept", "status": "Done", "note": "design/concept.md" },
    { "name": "2. Pillars", "status": "Done", "note": "Losing is my fault" },
    { "name": "3. Research", "status": "Partial", "note": "" },
    { "name": "4. Core loop", "status": "Partial", "note": "Session loop open" },
    { "name": "5. Prototype", "status": "Not started", "note": "" },
    { "name": "6. Playtest", "status": "Not started", "note": "" },
    { "name": "7. Specs", "status": "Partial", "note": "fog spread" },
    { "name": "8. Scope", "status": "Not started", "note": "" },
    { "name": "9. Handoff", "status": "Not started", "note": "" }
  ],
  "decisions": { "pending": 2, "accepted": 1,
    "latest": [ "Lanterns burn 6 turns · Pending", "Fog spreads one tile per turn · Accepted", "No random lantern failures · In GDD" ] },
  "log": [
    { "date": "2026-12-19", "text": "Board switched on." },
    { "date": "2026-12-18", "text": "Pillars approved." },
    { "date": "2026-12-17", "text": "Concept written." }
  ]
}
