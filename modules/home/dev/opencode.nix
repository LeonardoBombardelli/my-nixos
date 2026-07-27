{ ... }:
{
  programs.opencode = {
    enable = true;

    settings = {
      small_model = "deepseek/deepseek-v4-flash";
      compaction = {
        auto = true;
        prune = true;
        tail_turns = 1;
      };
      tool_output = {
        max_lines = 200;
        max_bytes = 30000;
      };
    };
  };
}
