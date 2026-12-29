{
  programs.git = {
    enable = true;
    # Both systems also need Git for rebuilding from a checkout.
    package = null;
    lfs.enable = true;
    settings.user = {
      name = "kartavkun";
      email = "nikitarobezhko@yandex.ru";
    };
  };
}
