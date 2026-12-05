{
  locked = bind: { _props.allow-when-locked = true; } // bind;

  floatingTerminal = key: appId: command: {
    binds.${key}.spawn = [
      "foot"
      "--app-id"
      appId
    ]
    ++ command;

    _children = [
      {
        window-rule._children = [
          {
            match._props.app-id = "^${appId}$";
            open-floating = true;
          }
        ];
      }
    ];
  };
}
