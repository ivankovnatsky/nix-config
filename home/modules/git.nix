{ ... }:

{
  programs.git = {
    enable = true;

    extraConfig = {
      commit.gpgsign = true;

      core = {
        editor = "nvim";
        filemode = true;
      };

      include.path = "~/.config/git/config-home";
      includeIf."gitdir:~/Sources/Work/".path = "~/.config/git/config-work";

      merge.tool = "vimdiff";

      mergetool = {
        keepBackup = false;
        prompt = true;
      };

      mergetool."vimdiff".cmd =
        "nvim -d $BASE $LOCAL $REMOTE $MERGED -c '$wincmd w' -c 'wincmd J'";

      pull.rebase = false;
      push.default = "current";
    };
  };

  home.file = {
    ".config/git/config-home" = {
      text = ''
        [user]
        	email = "user@example.com"
        	name = "Ivan Kovnatsky"
        	signingKey = "user@example.com"
      '';
    };

    ".config/git/config-work" = {
      text = ''
        [user]
        	email = "user@work.example.com"
        	name = "Ivan Kovnatsky"
        	signingKey = "user@work.example.com"
      '';
    };
  };
}
