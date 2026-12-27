# Security

Please report vulnerabilities privately through **Security → Report a vulnerability** on the GitHub
repository, not in a public issue. Include your system, the version (`vitals --version`) and the
steps to reproduce. You will get a reply within a week.

Worth knowing:

- vitals reads system files and runs the system's own tools (`df`, `gio`, `ps`, `netstat` and
  similar). It makes no network connections of its own, except when you run `vitals update`, which
  fetches the latest release and the install script from GitHub.
- It can send signals to processes and move files to the trash, and delete rebuildable folders (such as `node_modules` and `target`) for good, all only after a
  confirmation. It runs `git` to see what a folder's repository tracks and ignores.
- Blood, the language it is built with, is pre-alpha.

Only the latest release is supported.
