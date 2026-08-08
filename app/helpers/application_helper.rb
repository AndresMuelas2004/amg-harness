module ApplicationHelper
  # The navigation sections, in sidebar order. Home leads (the hub / landing);
  # the agent follows. Labels come from t("nav.<key>"). Mobile has no bottom bar —
  # sections are reached from Home and return with the top bar's back chevron.
  def nav_sections
    [
      { key: "home", controller: "home", path: root_path },
      { key: "agent", controller: "agent", path: agent_path },
      { key: "theory", controller: "theory", path: theory_path },
      { key: "profile", controller: "profiles", path: profile_path },
      { key: "foods", controller: "foods", path: foods_path },
      { key: "diary", controller: "diary", path: diary_path },
      { key: "training", controller: "training_profiles", path: edit_training_profile_path },
      { key: "settings", controller: "settings", path: settings_path }
    ]
  end

  def active_section?(section)
    controller_name == section[:controller]
  end

  # The agent is one tap from every screen: the shell docks a launcher at the foot
  # of the content column. Two screens skip it — Home, which carries the agent as
  # its own card, and the agent itself.
  def agent_dock?
    !controller_name.in?(%w[ home agent ])
  end
end
