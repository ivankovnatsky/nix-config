{ lib, osConfig, ... }:
{
  # Appended after home/git's include so these win. Both identities sign with
  # the Mooing GPG key (5662DFA75DBE66B9), which carries both uids.
  programs.git.includes = lib.mkAfter [
    # Default: this machine's identity, rendered from sops (darwin/git-identity.nix)
    { path = osConfig.sops.templates."git-identity".path; }
    # Main GitHub identity for my own repos
    {
      condition = "gitdir:~/Sources/github.com/ivankovnatsky/";
      contents.user = {
        name = "Ivan Kovnatsky";
        email = "75213+ivankovnatsky@users.noreply.github.com";
        signingKey = "75213+ivankovnatsky@users.noreply.github.com";
      };
    }
  ];

  # FIXME: Re-enable once GitHub auth for this identity is sorted out.
  # Disables the interactive `gh auth login` prompt from home/git.
  home.activation.ghAuth = lib.mkForce (lib.hm.dag.entryAfter [ "writeBoundary" ] "");
}
