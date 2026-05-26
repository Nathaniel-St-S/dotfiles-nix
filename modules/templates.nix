_: {
  flake.templates = {
    c = {
      path = ../templates/c-cpp;
      description = "C/C++ development environment";
    };
    zig = {
      path = ../templates/zig;
      description = "Zig development environment";
    };
    python = {
      path = ../templates/python;
      description = "Python development environment";
    };
    typst = {
      path = ../templates/typst;
      description = "Typst development environment";
    };
  };
}
