# Voice: narration, auditions, pronunciation, languages

## Engine and keys

ElevenLabs worked well (`eleven_v4` for English, `eleven_v3` for African
French). Keep the API key in the environment (`ELEVENLABS_API_KEY`); never
print, log or commit it, and never ask for it in chat. Check access first
(list models, plan, credits).

## Auditions

- Search the voice library for the brief's accent and language; rank by
  quality category, intended use (narration, conversational) and usage, but
  don't pretend to judge by ear: you can't hear the samples.
- Read the same real passage with every candidate: two or three actual lines
  including the brand name and the tagline. One line isn't enough to judge
  warmth or pacing.
- Send every sample as a file with name, accent and library description; wait
  for the pick. Offer an engine A/B on the chosen voice (a newer model often
  sounds more natural).
- Expect "compelling", "real", "not too serious, expressive but not
  exaggerated" as the target. Polished-but-flat voices get rejected.

## Pronunciation

- Fix it in the text sent to the engine, never on screen: keep a map of
  display text → spoken spelling per language (e.g. `urlinq` → `yourlink`,
  `urlinq.com` → `yourlink dot com` / `yourlink point com`). Apply it only
  when building the request.
- Tell the engine the language when it takes a setting for it, and respell
  what it might read in another one ("3D" → "trois D").
- Verify with speech-to-text (`scripts/stt_check.mjs`, transcribed as
  English): the brand should come back spelled the way it's meant to sound.
  A French engine read "urlink" as "hurlinc"; "yourlink" fixed it everywhere.
  Check every line containing the name, not just the first.
- Speech-to-text corrects to the words it expects, so it proves the words are
  there, not that they are pronounced well. For a doubtful read, compare takes
  with a phoneme recogniser (one with no language model), and ask the client
  to confirm by ear.
- A cloned voice reads best on the engine it was made for. On another one it
  can mispronounce basic words. Check which models the voice is verified for
  (in ElevenLabs, `high_quality_base_model_ids` on the voice) and use one.
- When a language's speakers use the brand's original pronunciation, say so in
  the brief and spell for it in that language too.

## One take per language

- Send the whole script in one request and play the result whole. Voiced scene
  by scene, an engine can drift until it sounds like another person mid-film,
  and the mood jumps from line to line.
- Never edit inside the audio: no splitting, splicing, inserted silence or
  trimmed gaps. It clips words and leaves glitches. Trim only the silence at
  the very start and end.
- Put pacing in the request instead: punctuation, paragraph breaks, and the
  pause markers that engine supports. Read the provider's current docs first,
  since engines differ in what they accept.
- Go easy on tone tags. A tag per line sounds performed, and some come back as
  a cough or a breath. An understated read with higher stability holds up
  better.
- A wrong take is regenerated, not repaired. Check each one with
  speech-to-text, sound events included: every word, the brand, nothing extra.

If a film has to be voiced scene by scene (many short cuts, one line changing
often), pass the neighbouring lines as context (`previous_text` / `next_text`)
and listen for drift between clips.

## Timing from the read

Keep the character alignment, or run forced alignment on an approved take, and
turn it into word timings mapped back to the on-screen words. Scenes cut to
the real read (see `remotion-architecture.md`): when the picture needs more
room, the picture moves, not the audio. Store a manifest per language: file,
duration, words with start/end.

## Keep what works

- If the client approves a take, that exact file is the film's narration: time
  it with forced alignment and note its source in the manifest. Regeneration
  won't reproduce it. So audition on the full script once the voice is close.
- In a film voiced scene by scene, re-voice only the lines that changed
  (`--only scene,scene`), so approved clips survive.
- Let the timeline detect stale clips: if a clip's words no longer match the
  script line (letters and digits only), estimate the read until it's
  re-voiced.

## Language versions

- Write each language's script for its own audience, free to differ in words
  and order. A script that follows the other language line by line sounds
  translated and is harder to follow.
- Localise the story, not just the words: a local hero, local names, local
  phone formats and currency.
- Taglines are adapted, not translated: catchy and familiar to that audience
  ("Your network is your net worth" → "Votre réseau vaut de l'or"). If the
  brand line is part of the identity, keep it on screen in the original with
  the local line under it, and narrate the local line.
- A pun that only works in one language can still be shown in that language
  (the logo spelling "your link") with a spoken bridge in the other
  ("Votre lien… your link").
