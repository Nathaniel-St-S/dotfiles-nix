def main [
  host: string
  target: string
  --user (-u): string = "nathaniels"
  --phases (-p): string = ""
] {
  let work = (mktemp -d)
  try { install-host $host $target $work $user $phases } catch {|e|
    rm -rf $work
    error make { msg: $e.msg }
  }
  rm -rf $work
}

def install-host [host: string, target: string, work: string, user: string, phases: string] {
  let email = "savoury.nathaniel@gmail.com"
  let files = $"($work)/files"       # root on the new machine.
  let repo = $"($work)/secrets"      # secrets repo to be cloned and wiped.
  let age_dir = $"($files)/persist/etc/age" # specific age path in case of impermanence
  let ssh_dir = $"($files)/persist/home/($user)/.ssh" # specific shh path in case of impermanecne
  let id = $"($work)/identity.txt"
  let hw = $"($env.PWD)/modules/hosts/($host)"
  let ssh_opts = ["-o" "StrictHostKeyChecking=no" "-o" "UserKnownHostsFile=/dev/null"]
  let remote = $"root@($target)"

  # hardware report from the target itself; tracked so the flake can see it
  if ("SSHPASS" in $env) { ^sshpass -e ssh-copy-id ...$ssh_opts $remote }
  mkdir $hw
  ^ssh ...$ssh_opts $remote "nix --extra-experimental-features 'nix-command flakes' run nixpkgs#nixos-facter -- -o /tmp/facter.json"
  ^scp ...$ssh_opts $"($remote):/tmp/facter.json" $"($hw)/facter.json"
  ^git add --intent-to-add -f $"($hw)/facter.json"

  mkdir $age_dir $ssh_dir
  ^chmod 700 $ssh_dir
  # new age and ssh keys for the machine. nothing should be persisted on the machine running the command.
  ^age-keygen -o $"($age_dir)/key.txt"
  ^chmod 600 $"($age_dir)/key.txt"
  ^ssh-keygen -q -t ed25519 -N "" -C $email -f $"($ssh_dir)/id_ed25519"
  let pub = (^age-keygen -y $"($age_dir)/key.txt" | str trim)

  # clone the secrets repo and record the new machines's public keys
  ^git clone git@codeberg.org:Nathaniel-St-S/secrets.git $repo
  mkdir $"($repo)/hosts/($host)"
  $"($pub)\n" | save -f $"($repo)/hosts/($host)/age-key.pub"
  cp $"($ssh_dir)/id_ed25519.pub" $"($repo)/hosts/($host)/ssh-key.pub"

  ^sudo cat /persist/etc/age/key.txt | save -f $id
  ^chmod 600 $id

  # re-encrypt only the files the new machine will be usisng.
  let rules = (^nix eval --json --file $"($repo)/secrets.nix" | from json | transpose file rule)
  for r in $rules {
    if ($pub in $r.rule.publicKeys) {
      let recipients = ($r.rule.publicKeys | each {|k| ["-r" $k] } | flatten)
      let path = $"($repo)/($r.file)"
      ^age -d -i $id $path | ^age ...$recipients -o $"($path).new"
      mv -f $"($path).new" $path
    }
  }
  # adding new keys to secrets since it will be wiped on boot.
  ^git -C $repo add -A
  ^git -C $repo commit -m $"add ($host)"
  ^git -C $repo push

  # pick up the new secrets revision, then install
  ^nix flake update secrets
  let auth = if ("SSHPASS" in $env) { ["--env-password"] } else { [] }
  let ph = if $phases == "" { [] } else { ["--phases" $phases] }
  ^nixos-anywhere --flake $".#($host)" ...$auth ...$ph --extra-files $files --chown $"/persist/home/($user)" "1000:100" --target-host $remote
  print $"Installed ($host). Commit modules/hosts/($host)/facter.json and flake.lock in the dotfiles repo."
}
