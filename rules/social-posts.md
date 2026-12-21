# Rules for social posts

How a post for each network is written, for every marketing skill that writes posts (announcements, campaign pages). Those skills read this file before they draft the first post; this file is the only place these rules are defined. Which channels get a post is in **Language, voice and channels** of [marketing.md](marketing.md).

**One post per channel**, each written for its network, not the same text pasted three times:

- **X: at most 280 characters, links and hashtags included.** One idea, at most two hashtags, one post and not a thread. Plain text, since X shows no Markdown. **Measure it, never estimate:** see **The length of an X post**.
- **LinkedIn:** the first two lines must work alone, since the rest is folded. Short paragraphs, plain text without Markdown, at most three hashtags at the end, under 3,000 characters.
- **Reddit: a title and a body, no hashtags and no hard sell.** Reddit communities dislike advertising: write as the person who made it, say so openly ("I make …"), say what it does, what it doesn't do yet if the sources say so, and end with a real question or an offer to answer some. No slogans, superlatives, emoji or "sign up now": a plain link at most, in place of the profile's call to action. Title under 300 characters. Don't name a subreddit unless the profile does, and remind the person to check the community's rules on self-promotion.
- **Any other channel:** the form that network takes (length, title or not, tone, links, plain text or Markdown). A limit you aren't sure of: say so to the person instead of stating it as a fact.

## The length of an X post

X counts **every link as 23 characters, whatever its length**. Write the post's exact text to a temporary file outside the repository, with every link starting with `https://` and `https://example.com` in place of each link placeholder, and count it with this command, which counts links as 23 and characters, not bytes, in any locale:

```
perl -CSD -0777 -ne 's/\s+\z//; s#https?://\S*[^\s.,;:!?)\]}"\x27]#"x" x 23#ge; print length, "\n"' <file>
```

No `perl`: put 23 times `x` in place of each link and use `LC_ALL=C.UTF-8 wc -m` (on macOS `LC_ALL=en_US.UTF-8`). Add one for every emoji and every Chinese, Japanese or Korean character (X counts them as two). Delete the file.

**Over 280: rewrite it shorter** by dropping a detail, a hashtag or an adjective, then count again. Never cut it off mid-word or mid-sentence, and never end it with "…" to make it fit. **Count again after every change**, also one the person asked for. Show the count next to the X heading in the chat; it isn't saved in the file.
