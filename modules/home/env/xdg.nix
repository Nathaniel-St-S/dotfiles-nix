_: {
  flake.modules.xdg.home = { config, ... }: {
    home.preferXdgDirectories = true;

    xdg = {
      enable = true;
      userDirs = {
        enable = true;
        createDirectories = true;
        setSessionVariables = false;
        templates = "${config.home.homeDirectory}/Templates";
      };
      mimeApps.enable = true;
    };

    home.file = {
      "${config.xdg.userDirs.templates}/template.c".text = ''
        #include <stdio.h>
        #include <stdlib.h>

        int main(int argc, char *argv[]) {
            printf("Hello, World!\n");
            return EXIT_SUCCESS;
        }
      '';

      "${config.xdg.userDirs.templates}/template.cpp".text = ''
        #include <iostream>

        int main(int argc, char *argv[]) {
            std::cout << "Hello, World!" << std::endl;
            return 0;
        }
      '';

      "${config.xdg.userDirs.templates}/template.py".text = ''
        #!/usr/bin/env python3

        def main():
            print("Hello, World!")

        if __name__ == "__main__":
            main()
      '';

      "${config.xdg.userDirs.templates}/template.rs".text = ''
        fn main() {
            println!("Hello, World!");
        }
      '';

      "${config.xdg.userDirs.templates}/template.zig".text = ''
        const std = @import("std");
        const Init = std.process.Init;
        const Io = std.Io;

        pub fn main(init: Init) !void {
            const io = init.io;
            try Io.File.stdout().writeStreamingAll(io, "Hello, World!\n");
        }
      '';

      "${config.xdg.userDirs.templates}/template.elm".text = ''
        module Main exposing (main)

        import Html exposing (Html, text)

        main : Html msg
        main =
            text "Hello, World!"
      '';

      "${config.xdg.userDirs.templates}/template.typ".text = ''
        #set document(title:  [Temp Title])
        #set page(
          paper: "us-letter",
          header: [
            #set text(8pt)
            #smallcaps[Nathaniel Savoury]
            #h(1fr) #context datetime.today().display("[month repr:long] [day], [year]")
            #v(-5pt)
            #line(
              length: 100%,
              stroke: 0.5pt + black
            )
          ],
          footer: context align(center)[
            -- #counter(page).display() --
          ]
        )
        #linebreak()

        #set par(
          justify: true,
          leading: 1em
        )
        #set text(
          font: "New Computer Modern",
          size: 11pt 
        )

        #set math.vec(delim: "[")

        #show title: set text(size: 17pt)
        #show title: set align(center)
        #title[Temp Title]

        #linebreak()
      '';

      "${config.xdg.userDirs.templates}/template.clj".text = ''
        (ns main)

        (defn -main
          [& args]
          (println "Hello, World!"))
      '';

      "${config.xdg.userDirs.templates}/template.java".text = ''
        public class Main {
            public static void main(String[] args) {
                System.out.println("Hello, World!");
            }
        }
      '';
    };
  };
}
