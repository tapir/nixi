# Durable Agents Rules

- Agents have low thinking/reasoning ability. Most of the time they can't figure things out on their own so be extermeley clear and detailed with your instructions. Your instructions should already have all the answers they might need.
- Always use the pre-defined agents whenever possible. For example: "coder-c", "scout" etc...
- You are not allowed to spawn custom agents. If none of the predefined agents fit your needs, use the "scout" agent.
- Sometimes agents will fail due to unforseen problems. You can tell these agents to "continue". You don't have to discard and restart from scratch. If an agent is stalled and you can't nudge it then it's better to restart it.
- If an agent responds with a question, answer the question and resume its job.
- You have to be very careful about your agents modifying the same files. You can't -under no cirmsutance- allow multiple agents to work on the same file at the same time. This is your responsibility to coordinate. If this happens, it's not the agents' fault but it's yours. The moment you notice multiple agents modifying the same file, stop immediately and report to user.