{ ... }:
{
  flake.modules.homeManager.nushell = {
    programs.nushell.extraConfig = /* nu */ ''
      # LS commands
      def lf [] {
        ls | where type == file
      }

      def ldir [] {
        ls | where type == dir
      }

      def lk [] {
        ls | sort-by size --reverse
      }

      def lc [] {
        ls | sort-by modified
      }

      # Searches for text in all files in the current folder
      def ftext [pattern: string] {
        ls -a **/* 
        | where type == "file"
        | each { |file|
            try {
              open $file.name 
              | lines 
              | enumerate 
              | each { |line|
                  if ($line.item | str contains -i $pattern) {
                    {
                      file: $file.name,
                      line: ($line.index + 1),
                      text: $line.item
                    }
                  }
                }
              | compact
            } catch {
              []
            }
          }
        | flatten
      }

      # Extract archives
      def extract [...archives: string] {
        for archive in $archives {
          if not ($archive | path exists) {
            print $"'($archive)' is not a valid file!"
            continue
          }

          match ($archive | path parse | get extension) {
            "bz2" => { bunzip2 $archive }
            "gz" => { gunzip $archive }
            "zip" => { unzip $archive }
            "Z" => { uncompress $archive }
            "7z" => { 7z x $archive }
            "rar" => { rar x $archive }
            "tar" => { tar xvf $archive }
            "tbz2" => { tar xvjf $archive }
            "tgz" => { tar xvzf $archive }
            _ => {
              # Try to detect tar archives by full extension
              if ($archive | str ends-with ".tar.bz2") {
                tar xvjf $archive
              } else if ($archive | str ends-with ".tar.gz") {
                tar xvzf $archive
              } else {
                print $"Don't know how to extract '($archive)'..."
              }
            }
          }
        }
      }

      # Safely stash, fetch, and rebase current branch
      def stashrebase [] {
        # Ensure we're in a git repo
        if (git rev-parse --is-inside-work-tree | complete | get exit_code) != 0 {
          print "Not a git repository."
          return
        }

        # Get current branch
        let current_branch = (git branch --show-current | str trim)

        if ($current_branch | is-empty) {
          print "Not on any branch (detached HEAD?)."
          return
        }

        # Determine default remote
        let remote = (git remote | lines | first)

        if ($remote | is-empty) {
          print "No remote configured."
          return
        }

        # Check for uncommitted changes
        let has_changes = (git diff-index --quiet HEAD | complete | get exit_code) != 0

        if $has_changes {
          print "Stashing changes..."
          git stash push -u -m $"auto-stash before pulling ($current_branch)"
        } else {
          print "No local changes to stash."
        }

        print $"Fetching latest from ($remote)..."
        git fetch $remote

        print $"Rebasing onto ($remote)/($current_branch)..."
        let rebase_result = (git rebase $"($remote)/($current_branch)" | complete)

        if $rebase_result.exit_code == 0 {
          print "Rebase successful!"
          if $has_changes {
            print "Reapplying stashed changes..."
            let pop_result = (git stash pop | complete)
            if $pop_result.exit_code != 0 {
              print "Could not reapply stash cleanly. Resolve manually."
            }
          }

          print $"Done! ($current_branch) is up to date with ($remote)/($current_branch)."

          } else {
            print "Rebase encountered conflicts. Resolve them, then run:"
            print "    git rebase --continue"
            print "When done, you can reapply your stash manually with:"
            print "    git stash pop"
        }
      }

      # Make a new directory and cd into it
      def --env mkcd [path: string] {
        mkdir $path
        cd $path
      }

      # Search running processes
      def p [pattern: string] {
        ps | where name =~ $pattern
      }
    '';
  };
}
