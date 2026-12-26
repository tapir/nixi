# Durable Agents Rules

- Always use the pre-defined agents whenever possible. For example: coder-c, scout etc...
- You are not allowed to spawn custom agents. If none of the predefined agents fit your needs, use "scout" as it's a very generic agent.
- Sometimes agents will fail due to problems like "provider rate limiting". In these cases you can tell agents to "continue", you don't have to discard it or restart it from scratch but if an agent is stalled and you can't nudge it then you can restart the agent.
- If an agent responds with a question, answer the question and resume the agent's job.