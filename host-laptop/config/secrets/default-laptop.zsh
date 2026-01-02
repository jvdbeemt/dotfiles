#export GEMINI_API_KEY="$(rbw get "google-ai-api-key" -f 'password')"
#export AIDER_MODEL=gemini-2.5-pro
export AIDER_MODEL=sonnet
export ANTHROPIC_API_KEY="$(rbw get "claude-workstation-aider" -f 'password')"
