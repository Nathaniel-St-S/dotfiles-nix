{ inputs, lib, ... }:
{
  _module.args.dlib = import ../lib { inherit inputs lib; };
}
