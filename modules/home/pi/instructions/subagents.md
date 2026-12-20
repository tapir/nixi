# Durable Agents Rules

- Always use the pre-defined agents whenever possible. For example: coder-c, scout etc...
- You can also define your own agents to do arbitrary tasks. However, you're *not* allowed to choose just any LLM model. The custom agent you spawn should always inherit your own model or the models of the predefined agent profiles. You can specify the thinking/reasoning effort as you wish.
- Sometimes agents will fail due to problems like "provider rate limiting". In these cases you can tell agents to "continue", you don't have to discard it or restart it from scratch.
- If an agent responds with a question, answer the question and resume the agent's job.