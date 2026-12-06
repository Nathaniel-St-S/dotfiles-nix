{ lib, kdl }:
let
  inherit (lib)
    concatStringsSep
    elem
    escapeShellArgs
    filterAttrs
    mapAttrs
    mapAttrsToList
    ;

  mk = kind: attrs: { inherit kind; } // attrs;

  knownCompositors = [
    "niri"
    "mango"
    "umbriel"
  ];

  plainArg = a: builtins.match "[A-Za-z0-9_@%+=:./-]+" a != null;
  shellJoin = argv: if lib.all plainArg argv then concatStringsSep " " argv else escapeShellArgs argv;

  niriTranslate =
    cmds: act:
    let
      run =
        name:
        let
          argv = cmds.${name} or null;
        in
        if argv == null then
          { skip = "no command '${name}' (the selected provider doesn't offer it)"; }
        else
          { action = kdl.spawn argv; };

      byDir = table: { action = table.${act.dir}; };
      pct = d: "${if d > 0 then "+" else ""}${toString (builtins.floor (d * 100))}%";
    in
    {
      cmd = run act.name;
      spawn = {
        action = kdl.spawn act.argv;
      };
      close = {
        action = "close-window";
      };
      quit = {
        action = "quit";
      };
      fullscreen = {
        action = "fullscreen-window";
      };
      maximize = {
        action = "maximize-column";
      };
      floating = {
        action = "toggle-window-floating";
      };
      switchFloating = {
        action = "switch-focus-between-floating-and-tiling";
      };
      overview = {
        action = "toggle-overview";
      };
      layoutCycle = {
        skip = "foreign";
      };
      layoutSet = {
        skip = "foreign";
      };
      toggleTabbed = {
        action = "toggle-column-tabbed-display";
      };
      centerColumn = {
        action = "center-column";
      };
      focusColumnEdge = {
        action = "focus-column-${act.edge}";
      };
      moveColumnEdge = {
        action = "move-column-to-${act.edge}";
      };
      consumeOrExpel = {
        action = "consume-or-expel-window-${act.dir}";
      };
      consume = {
        action = "consume-window-into-column";
      };
      expel = {
        action = "expel-window-from-column";
      };
      cycleWidth = {
        action = if act.reverse then "switch-preset-column-width-back" else "switch-preset-column-width";
      };
      cycleHeight = {
        action = "switch-preset-window-height";
      };
      expandWidth = {
        action = "expand-column-to-available-width";
      };
      resizeWidth = {
        action = kdl.action "set-column-width" [ (pct act.delta) ];
      };
      resizeHeight = {
        action = kdl.action "set-window-height" [ (pct act.delta) ];
      };
      focus = byDir {
        left = "focus-column-left";
        right = "focus-column-right";
        up = "focus-window-or-workspace-up";
        down = "focus-window-or-workspace-down";
      };
      move = byDir {
        left = "move-column-left-or-to-monitor-left";
        right = "move-column-right-or-to-monitor-right";
        up = "move-window-up-or-to-workspace-up";
        down = "move-window-down-or-to-workspace-down";
      };
      workspace = {
        action = kdl.action "focus-workspace" [ act.n ];
      };
      sendToWorkspace = {
        action = kdl.action "move-column-to-workspace" [ act.n ];
      };
      workspaceStep = byDir {
        next = "focus-workspace-down";
        prev = "focus-workspace-up";
      };
      sendToWorkspaceStep = byDir {
        next = "move-column-to-workspace-down";
        prev = "move-column-to-workspace-up";
      };
      moveWorkspace = byDir {
        next = "move-workspace-down";
        prev = "move-workspace-up";
      };
      workspaceLast = {
        action = "focus-workspace-previous";
      };
      scratchpadToggle = run "popupTerminal";
      scratchpadSend = {
        skip = "foreign";
      };
      scratchpadRestore = {
        skip = "foreign";
      };
      focusMonitor = {
        action = "focus-monitor-${act.dir}";
      };
      screencastWindow = {
        action = "set-dynamic-cast-window";
      };
      screencastOutput = {
        action = "set-dynamic-cast-monitor";
      };
      screencastClear = {
        action = "clear-dynamic-cast-target";
      };
      dpmsOff = {
        action = "power-off-monitors";
      };
      inhibitShortcuts = {
        action = "toggle-keyboard-shortcuts-inhibit";
      };
      niri = {
        action = act.raw;
      };
      mango = {
        skip = "foreign";
      };
      umbriel = {
        skip = "foreign";
      };
    }
    .${act.kind} or {
      skip = "no niri equivalent for '${act.kind}'";
    };

  umbrielTranslate =
    cmds: act:
    let
      run =
        name:
        let
          argv = cmds.${name} or null;
        in
        if argv == null then
          { skip = "no command '${name}' (the selected provider doesn't offer it)"; }
        else
          { action = "spawn ${shellJoin argv}"; };

      byDir = table: { action = table.${act.dir}; };
      signed = d: "${if d > 0 then "+" else ""}${toString d}";
    in
    {
      cmd = run act.name;
      spawn = {
        action = "spawn ${shellJoin act.argv}";
      };
      close = {
        action = "window-close";
      };
      quit = {
        action = "session-quit";
      };
      fullscreen = {
        action = "window-toggle-fullscreen";
      };
      maximize = {
        action = "window-toggle-maximize";
      };
      floating = {
        action = "window-toggle-floating";
      };
      switchFloating = {
        action = "window-focus-switch-floating";
      };
      overview = {
        action = "overview-toggle";
      };
      layoutCycle = {
        action = "workspace-set-layout toggle";
      };
      layoutSet = {
        action = "workspace-set-layout ${act.mode}";
      };
      toggleTabbed = {
        action = "column-toggle-tabbed";
      };
      centerColumn = {
        action = "column-center";
      };
      focusColumnEdge = {
        action = "column-focus-${act.edge}";
      };
      moveColumnEdge = {
        action = "column-move-to-${act.edge}";
      };
      consumeOrExpel = {
        action = "window-consume-or-expel-${act.dir}";
      };
      consume = {
        action = "window-consume-from-right";
      };
      expel = {
        action = "window-consume-or-expel-right";
      };
      cycleWidth = {
        action = if act.reverse then "window-cycle-primary-extent-back" else "window-cycle-primary-extent";
      };
      cycleHeight = {
        action = "window-cycle-secondary-extent";
      };
      expandWidth = {
        action = "window-set-primary-extent 1.0";
      };
      resizeWidth = {
        action = "window-modify-primary-extent ${signed act.delta}";
      };
      resizeHeight = {
        action = "window-modify-secondary-extent ${signed act.delta}";
      };
      focus = byDir {
        left = "window-focus-left";
        right = "window-focus-right";
        up = "window-focus-or-workspace-up";
        down = "window-focus-or-workspace-down";
      };
      move = byDir {
        left = "window-move-or-output-left";
        right = "window-move-or-output-right";
        up = "window-move-or-workspace-up";
        down = "window-move-or-workspace-down";
      };
      workspace = {
        action = "workspace-switch ${toString act.n}";
      };
      sendToWorkspace = {
        action = "column-move-to-workspace ${toString act.n}";
      };
      workspaceStep = byDir {
        next = "workspace-next";
        prev = "workspace-previous";
      };
      sendToWorkspaceStep = byDir {
        next = "column-move-to-workspace-next";
        prev = "column-move-to-workspace-previous";
      };
      moveWorkspace = byDir {
        next = "workspace-move-down";
        prev = "workspace-move-up";
      };
      workspaceLast = {
        action = "workspace-focus-last";
      };
      scratchpadToggle = {
        action = "scratchpad-toggle";
      };
      scratchpadSend = {
        action = "window-toggle-scratchpad";
      };
      scratchpadRestore = {
        action = "window-restore-from-scratchpad";
      };
      focusMonitor = {
        action = "output-focus-${act.dir}";
      };
      screencastWindow = {
        action = "screencast-set-window";
      };
      screencastOutput = {
        action = "screencast-set-output";
      };
      screencastClear = {
        action = "screencast-clear";
      };
      dpmsOff = {
        action = "dpms-off";
      };
      inhibitShortcuts = {
        action = "shortcuts-inhibit-toggle";
      };
      niri = {
        skip = "foreign";
      };
      mango = {
        skip = "foreign";
      };
      umbriel = {
        action = act.raw;
      };
    }
    .${act.kind} or {
      skip = "no umbriel equivalent for '${act.kind}'";
    };

  mangoSpawn =
    argv:
    if lib.all plainArg argv then
      "spawn,${concatStringsSep " " argv}"
    else
      "spawn_shell,${escapeShellArgs argv}";

  mangoTranslate =
    cmds: act:
    let
      run =
        name:
        let
          argv = cmds.${name} or null;
        in
        if argv == null then
          { skip = "no command '${name}' (the selected provider doesn't offer it)"; }
        else
          { action = mangoSpawn argv; };
      n = toString (act.n or "");
    in
    {
      cmd = run act.name;
      spawn = {
        action = mangoSpawn act.argv;
      };
      close = {
        action = "killclient";
      };
      quit = {
        action = "quit";
      };
      fullscreen = {
        action = "togglefullscreen";
      };
      maximize = {
        action = "togglemaximizescreen";
      };
      floating = {
        action = "togglefloating";
      };
      overview = {
        action = "toggleworkspaceoverview,scroll_occupied";
      };
      layoutCycle = {
        action = "switch_layout";
      };
      layoutSet =
        let
          mapMode = {
            scrolling = "scroller";
            dwindle = "dwindle";
            master = "tile";
            stacking = "monocle";
          };
        in
        {
          action = "setlayout,${mapMode.${act.mode} or act.mode}";
        };
      cycleWidth = {
        action = "switch_proportion_preset";
      };
      expandWidth = {
        action = "set_proportion,1.0";
      };
      focus = {
        action = "focus_window_or_workspace,${act.dir}";
      };
      move = {
        action = "exchange_client,${act.dir}";
      };
      workspace = {
        action = "view,${n},0";
      };
      sendToWorkspace = {
        action = "tag,${n},0";
      };
      workspaceStep = {
        action = if act.dir == "next" then "viewtoright" else "viewtoleft";
      };
      sendToWorkspaceStep = {
        action = if act.dir == "next" then "tagtoright" else "tagtoleft";
      };
      scratchpadToggle = {
        action = "toggle_scratchpad";
      };
      scratchpadSend = {
        action = "minimized";
      };
      scratchpadRestore = {
        action = "restore_minimized";
      };
      focusMonitor = {
        action = "focusmon,${act.dir}";
      };
      switchFloating = {
        skip = "foreign";
      };
      toggleTabbed = {
        skip = "foreign";
      };
      centerColumn = {
        skip = "foreign";
      };
      focusColumnEdge = {
        skip = "foreign";
      };
      moveColumnEdge = {
        skip = "foreign";
      };
      consumeOrExpel = {
        action = "scroller_stack,${act.dir}";
      };
      consume = {
        skip = "foreign";
      };
      expel = {
        skip = "foreign";
      };
      cycleWidth = {
        skip = "foreign";
      };
      cycleHeight = {
        skip = "foreign";
      };
      expandWidth = {
        skip = "foreign";
      };
      resizeWidth = {
        skip = "foreign";
      };
      resizeHeight = {
        skip = "foreign";
      };
      moveWorkspace = {
        skip = "foreign";
      };
      workspaceLast = {
        skip = "foreign";
      };
      screencastWindow = {
        skip = "foreign";
      };
      screencastOutput = {
        skip = "foreign";
      };
      screencastClear = {
        skip = "foreign";
      };
      dpmsOff = {
        skip = "foreign";
      };
      inhibitShortcuts = {
        skip = "foreign";
      };
      niri = {
        skip = "foreign";
      };
      umbriel = {
        skip = "foreign";
      };
      mango = {
        action = act.raw;
      };
    }
    .${act.kind} or {
      skip = "no mango equivalent for '${act.kind}'";
    };

  backends = {
    niri.translate = niriTranslate;
    mango.translate = mangoTranslate;
    umbriel.translate = umbrielTranslate;
  };

  mangoMods = {
    Mod = "SUPER";
    Super = "SUPER";
    Ctrl = "CTRL";
    Control = "CTRL";
    Alt = "ALT";
    Shift = "SHIFT";
  };

  mangoKeys = {
    Comma = "comma";
    Period = "period";
    Minus = "minus";
    Equal = "equal";
    BracketLeft = "bracketleft";
    BracketRight = "bracketright";
    Space = "space";
  };

  act = {
    cmd = name: mk "cmd" { inherit name; };
    spawn = argv: mk "spawn" { inherit argv; };
    close = mk "close" { };
    quit = mk "quit" { };
    fullscreen = mk "fullscreen" { };
    maximize = mk "maximize" { };
    floating = mk "floating" { };
    switchFloating = mk "switchFloating" { };
    overview = mk "overview" { };
    layoutCycle = mk "layoutCycle" { };
    layoutSet = mode: mk "layoutSet" { inherit mode; };
    toggleTabbed = mk "toggleTabbed" { };
    centerColumn = mk "centerColumn" { };
    focusColumnEdge = edge: mk "focusColumnEdge" { inherit edge; }; # first|last
    moveColumnEdge = edge: mk "moveColumnEdge" { inherit edge; }; # first|last
    consumeOrExpel = dir: mk "consumeOrExpel" { inherit dir; }; # left|right
    consume = mk "consume" { };
    expel = mk "expel" { };
    cycleWidth = reverse: mk "cycleWidth" { inherit reverse; };
    cycleHeight = mk "cycleHeight" { };
    expandWidth = mk "expandWidth" { };
    resizeWidth = delta: mk "resizeWidth" { inherit delta; }; # e.g. -0.1 / 0.1
    resizeHeight = delta: mk "resizeHeight" { inherit delta; };
    focus = dir: mk "focus" { inherit dir; };
    move = dir: mk "move" { inherit dir; };
    workspace = n: mk "workspace" { inherit n; };
    sendToWorkspace = n: mk "sendToWorkspace" { inherit n; };
    workspaceStep = dir: mk "workspaceStep" { inherit dir; };
    sendToWorkspaceStep = dir: mk "sendToWorkspaceStep" { inherit dir; };
    moveWorkspace = dir: mk "moveWorkspace" { inherit dir; }; # next|prev
    workspaceLast = mk "workspaceLast" { };
    scratchpadToggle = mk "scratchpadToggle" { };
    scratchpadSend = mk "scratchpadSend" { };
    scratchpadRestore = mk "scratchpadRestore" { };
    focusMonitor = dir: mk "focusMonitor" { inherit dir; };
    screencastWindow = mk "screencastWindow" { };
    screencastOutput = mk "screencastOutput" { };
    screencastClear = mk "screencastClear" { };
    dpmsOff = mk "dpmsOff" { };
    inhibitShortcuts = mk "inhibitShortcuts" { };
    niri = raw: mk "niri" { inherit raw; };
    mango = raw: mk "mango" { inherit raw; };
    umbriel = raw: mk "umbriel" { inherit raw; };
  };

  mangoKey =
    combo:
    let
      parts = combo |> lib.splitString "+";
      mods = lib.init parts;
      key = lib.last parts;
      mod =
        m:
        mangoMods.${m}
          or (throw "my.keys: don't know how to write modifier '${m}' for mango (in '${combo}')");
      modStr = if mods == [ ] then "NONE" else mods |> map mod |> concatStringsSep "+";
    in
    "${modStr},${mangoKeys.${key} or key}";

  render =
    {
      backend,
      cmds,
      binds,
    }:
    let
      results =
        binds
        |> mapAttrs (
          _: b:
          if b.compositors != "all" && !(elem backend b.compositors) then
            { skip = "foreign"; }
          else
            backends.${backend}.translate cmds b.action
        );
    in
    {
      rendered = results |> filterAttrs (_: r: r ? action) |> mapAttrs (_: r: r.action);
      warnings =
        results
        |> mapAttrsToList (
          key: r:
          lib.optional (r ? skip && r.skip != "foreign") "my.keys (${backend}): ${key} not bound: ${r.skip}"
        )
        |> lib.concatLists;
    };
in
{
  inherit
    knownCompositors
    act
    mangoKey
    render
    ;
}
