lib: nushell: {
  path = "/bin/zsh";
  args = [
    "-l"
    "-c"
    "exec ${lib.getExe nushell}"
  ];
}
