# What is this?

The entire source codes of my blog "sonohen.github.io" powered by hugo.

## Local preview

Enter the Nix development shell to make Hugo, Dart Sass, Git, and Make available:

```sh
nix-shell
make check
```

Open http://localhost:1313/ to view the site, including drafts. Stop the server
with Ctrl+C. If the shell was already open when `shell.nix` changed, exit and
run `nix-shell` again to load the added dependencies.
