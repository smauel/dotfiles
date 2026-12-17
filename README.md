# dotfiles

## Dependencies

- [stow](https://www.gnu.org/software/stow/)
- [gitleaks](https://github.com/gitleaks/gitleaks)

## Setup

```sh
git clone git@github.com:smauel/dotfiles.git
cd dotfiles
./setup
```

`setup` symlinks everything in `home/` into `~` with stow, and enables a pre-commit hook that scans commits for secrets with gitleaks.
