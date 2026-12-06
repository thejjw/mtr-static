# mtr static builds

GitHub Actions builds the upstream 0.96 source for Linux x86-64 and ARM64 with musl. The workflow uploads archives and SHA-256 manifests for verification.

The Windows workflow builds and tests a candidate ZIP. For a public release,
repack the tested ZIP with the licenses under licenses/ and attach the exact
Cygwin and ncurses source packages from the Cygwin mirror, plus the pinned MTR
source. The candidate records and checks the DLL package versions so this step
can select matching sources. Publish SHA256SUMS of the repacked ZIP and upstream sources.

GitHub Releases carry the original upstream source archives and upstream sources
for the linked runtime libraries, alongside the binary archives and checksums.
The GitHub-generated source archives contain the build recipes.

The sources/ directory tracks the original archives and SHA-256 manifest.
Build jobs consume these committed source files.
