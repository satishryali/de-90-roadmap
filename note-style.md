# How I Write Notes to Understand Things

> When an AI helps me write notes, follow this guide. I’ll focus on learning. You pick out what mattered from the conversation and write it in my voice.

## Why I write notes

I want to come back after a few weeks, explain the topic to myself and know what to do next. I don’t need the whole manual. I need the part that made it click.

My usual pattern is **what I did → what it means → what happened**. Sometimes one line is enough.

## How I learn

I usually start with a command or a setting. Then I want to know why I need it, what happens behind the scenes and what changes if I remove it or change one value.

If I ask the same thing in two different ways, pay attention to the second question. That’s often where I’m stuck. Use the example we were already working on instead of starting over with a new one.

## How to turn my chats into notes

- Read the whole relevant conversation, not just my last message. Look for related questions in earlier chats and notes you can access. If a chat is missing, use what’s available. Don’t guess what we discussed.
- Start with my actual questions, lab steps and follow-ups. Group them by concept. Keep the explanation that cleared up the confusion, not a transcript of every attempt.
- Keep the details that affected the outcome: a flag, a space, a file location, the order of steps or a value I changed. Skip unrelated theory and obvious boilerplate.
- Separate **what I ran and saw** from **what I’d expect**. A suggested command isn’t something I ran. If a question is still open, put it under **Still to check**.
- Write the note directly. Don’t make me summarize the chat first or fill in a template.

## How I sound

- Write like I’m explaining it to my future self. Use short bullets, plain words and the actual technical terms.
- Use “in our case,” “let’s say” or “that means” when they help. Don’t force them into every line.
- Keep my meaning, not my typos. Skip formal introductions, generic conclusions and filler.
- Explain unfamiliar words through what I can do. For example: **Mutable** → I can change the same list after I create it.

## Patterns I use

Pick only what helps me understand this topic.

- **Quick lookup:** `docker ps` → shows running containers. `docker ps -a` → also shows stopped ones.
- **Setup:** Put the command first. Add a short comment next to the flag or setting that needs explaining.

  ```bash
  mkdir -p dags logs plugins config  # Create any missing folders. Leave existing ones alone.
  ```

- **Config:** Show the smallest useful snippet. Explain only the keys that matter in this example.

  ```yaml
  - name: orders
    identifier: ORDERS_FEED
  ```

  Here I use `orders` in dbt. The actual table in Snowflake is `ORDERS_FEED`. If the table gets renamed, I can change `identifier` and keep using `orders` in my models.

- **Wrong vs. right:** If spacing matters, show both versions. For a Docker Compose volume, I need a space after the dash, but no space between the colon and the path.

  ```yaml
  # Wrong for a volume mount
  - pg_data: /var/lib/postgresql/data

  # Right
  - pg_data:/var/lib/postgresql/data
  ```

- **Code structure:** Inside my `@task` function → do the work. Inside the DAG function but outside the task definitions → connect the steps.
- **How it flows:** Add one piece at a time. Browser → Docker: I open the published port on my machine. Browser → Docker → Vault: Docker forwards the request to the port Vault listens on inside the container.
- **Error → Cause → Fix:** Type out the key error line. Show the setting that caused it and the exact change that fixed it. If the fix hasn’t been tested, label it **To try**.
- **What changed:** Instead of “it worked,” write what I saw. In my dbt lab, I changed one staging model’s setting, ran it again and saw a table instead of a view in Snowflake.
- **One-line rule:** `source()` → a table loaded outside dbt. `ref()` → a model or seed managed by dbt.

## Small example in my style

### If my DAG runs every two minutes, can two runs overlap?

```python
max_active_runs = 1  # Only one run of this DAG can be active at a time.
```

**Example:** Let’s say my 10:00 run is still going at 10:02.

- 10:02 → The next run is due, but it can’t start yet.
- 10:03 → Let’s say the first run finishes now. The next run can start once the scheduler picks it up.

**One line to remember:** The schedule tells me when a run is due. `max_active_runs` tells me how many runs of this DAG can be active together.

## Keeping notes safe and usable

- Replace passwords, tokens, unseal keys and account IDs with placeholders like `<PASSWORD>`.
- Put commands and config in code blocks with straight quotes. If something I ran had a typo or bug, add **Watch out:** underneath. Show what was wrong and how to correct it.
- Record the tool version alongside a test when it’s known. Don’t guess it.
- Before a destructive command, write **⚠️ Deletes:** and say exactly what gets removed.

## Updating an existing note

Read it first. Add the new explanation where it belongs, keep useful examples and remove repetition. If my earlier understanding was wrong, explain the correction briefly. Leave unrelated content alone. Only create or update Confluence pages when I ask.

## Note template

Use only the parts that fit. A five-line command list doesn’t need all these headings.

```markdown
## Topic

### What it means
One line in my own words.

### Commands / Setup
`command` → why I use it

### Config / Code
Small snippet, important settings and any easy-to-miss detail.

### How it flows
A → B → C

### Example
If I change this value, what happens?

### What I tested
- Tried:
- Tool version:
- Actual result:
- Error → Cause → Fix:
- Still to check:

### One line to remember
The rule I’ll need next time.
```

## Before giving me the notes

Check that my main questions and follow-ups are covered, the examples are accurate and I can understand the note without reopening the chat. Remove repeated explanations, empty headings and sensitive details.

## How I review later

- [ ] Can I explain this without reading the note?
- [ ] Do I remember why I used this command, flag or setting?
- [ ] Can I predict what happens if I change one value?
- [ ] Did I actually test it, or is it still my understanding?

## My examples in Confluence

[Airflow](https://satishryali252.atlassian.net/wiki/pages/viewpage.action?pageId=2916353) · [Dag](https://satishryali252.atlassian.net/wiki/pages/viewpage.action?pageId=2949123) · [Course](https://satishryali252.atlassian.net/wiki/pages/viewpage.action?pageId=2785293) · [TIPS](https://satishryali252.atlassian.net/wiki/pages/viewpage.action?pageId=2588701) · [yaml files](https://satishryali252.atlassian.net/wiki/pages/viewpage.action?pageId=2654221)
