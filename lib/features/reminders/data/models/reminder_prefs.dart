/// What the person wants to be told, kept on the phone.
class ReminderPrefs {
  const ReminderPrefs({
    this.enabled = true,
    this.includeReason = true,
    this.includeQuote = true,
    this.quietAlert = true,
  });

  /// The switch over every notification.
  final bool enabled;
  final bool includeReason;
  final bool includeQuote;

  /// Whether to be told when a branch goes quiet.
  final bool quietAlert;

  ReminderPrefs copyWith({
    bool? enabled,
    bool? includeReason,
    bool? includeQuote,
    bool? quietAlert,
  }) => ReminderPrefs(
    enabled: enabled ?? this.enabled,
    includeReason: includeReason ?? this.includeReason,
    includeQuote: includeQuote ?? this.includeQuote,
    quietAlert: quietAlert ?? this.quietAlert,
  );
}
