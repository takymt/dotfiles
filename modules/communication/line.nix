{
  flake.modules.darwin.line.programs.mas.packages.LINE = 539883307;

  flake.modules.homeManager.line.launchd.agents.line = {
    enable = true;
    config = {
      ProgramArguments = [
        "/usr/bin/open"
        "-g"
        "-b"
        "jp.naver.line.mac"
      ];
      RunAtLoad = true;
    };
  };
}
