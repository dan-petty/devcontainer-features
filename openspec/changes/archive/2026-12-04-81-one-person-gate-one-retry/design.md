# Design

## Decisions

- Copy the merged template text now. Copier then finds the same text on the next update.
- Keep `_commit` of `.copier-answers.yml`. Only `copier update` moves it, and the open template pull request of this repository does that.
- Keep the provider-login gate in the person list. Item 5 of the list holds it, so the body of #80 and the text agree.

## Rejected alternatives

- Wait for the Copier update: the wrong list and the limit of 2 stay in force until Renovate opens its pull request.
- Edit `_commit` by hand: Copier would then skip the files that the template changed after v0.7.0.
