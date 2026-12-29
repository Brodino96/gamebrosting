{...}: {
  services.openssh = {
    enable = true;
    openFirewall = false;
    settings = {
      LogLevel = "VERBOSE";
      PasswordAuthentication = false;
      PermitRootLogin = "no";
      PubkeyAuthentication = "yes";
      X11Forwarding = false;
    };
  };

  security.audit = {
    enable = true;
    rules = [
      "-a always,exit -F arch=b64 -S execve -F auid>=1000 -F auid!=4294967295 -k user-commands"
      "-a always,exit -F arch=b32 -S execve -F auid>=1000 -F auid!=4294967295 -k user-commands"
    ];
  };

  security.auditd = {
    enable = true;
    settings = {
      max_log_file = 256;
      max_log_file_action = "ROTATE";
      num_logs = 8;
    };
  };
}
