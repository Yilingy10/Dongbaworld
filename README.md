# Dongba World

A small 3D village built entirely from Dongba (纳西东巴文) glyphs. Walk around, meet villagers, cook, play music, practise writing in the study, and look up what every glyph means.

一个完全由纳西东巴文字搭建的小村庄。可以四处走动、和村民互动、做饭、演奏音乐、在学字台练字，并查看每个字的释义。

## Run locally

Open a terminal in this folder and run:

```
python3 -m http.server 8000
```

Then open http://localhost:8000 in a browser. (Opening `index.html` directly from the file system will not work, because the page loads its data with `fetch`.)

## Controls

- WASD — walk · Shift — run · Space — jump · C — sit
- F — interact · G — put down · Q / E — turn · right-drag — look · scroll — zoom
- Click any glyph to see its meaning

## Shared villagers

Every visitor creates a villager the first time they open the game. Past visitors then walk around other people's villages as NPCs.

To switch the shared world on:

1. Create a free project at supabase.com.
2. Open **SQL Editor**, paste in `setup/supabase-setup.sql` and press **Run**.
3. In **Project Settings → API**, copy the project URL and the publishable (anon) key into the `SHARED` line in `index.html`.

Without these two values the game runs in local-only mode. To pin the author's villager into house no. 1 in every world, tick `pinned` on that row in the Table Editor.
