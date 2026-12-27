# Rules for this repository

Kotlin/Android app in three Gradle modules: `:domain` (pure Kotlin), `:platform`, `:app`.

- Fix the cause with the smallest change that does it, in the style of the code around it.
- Add or update tests for the behaviour you change.
- Before you finish, run `./gradlew :domain:test :platform:test :app:testDebugUnitTest` and make it pass.
- Never print or commit secrets. Never force-push or rewrite history.
- Commit your work with a message that says what changed, why, and what you did not verify.
