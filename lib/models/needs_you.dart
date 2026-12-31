import 'package:triage/models/pull_request.dart';
import 'package:triage/models/ticket.dart';

/// Everything that waits for me. A ticket is only in the first list it fits.
class NeedsYou {
  final List<Ticket> comments;
  final List<PullRequest> pullRequests;
  final List<Ticket> estimates;
  final List<Ticket> aging;

  const NeedsYou({
    this.comments = const [],
    this.pullRequests = const [],
    this.estimates = const [],
    this.aging = const [],
  });

  int get count =>
      comments.length + pullRequests.length + estimates.length + aging.length;
}

/// Something that became my turn, worth one notification.
class TurnEvent {
  /// The same for as long as nothing new happens, so it is told only once.
  final String id;
  final String title;
  final String body;

  const TurnEvent({required this.id, required this.title, required this.body});
}

/// Remembers which events were told, so a restart does not repeat them.
class TurnLog {
  static const _keep = Duration(days: 60);

  /// Event id, or a source with [_source] before it → when it was last there.
  final Map<String, DateTime> entries;
  TurnLog([Map<String, DateTime>? entries]) : entries = entries ?? {};

  static const _source = 'source:';

  /// The events of [source] not told before. The first time a source is read
  /// everything in it is old news, so nothing is returned.
  List<TurnEvent> take(String source, List<TurnEvent> events, DateTime now) {
    final known = entries.containsKey('$_source$source');
    final fresh = [
      for (final e in events)
        if (!entries.containsKey(e.id)) e,
    ];
    entries['$_source$source'] = now;
    for (final e in events) {
      entries[e.id] = now;
    }
    entries.removeWhere(
        (id, at) => !id.startsWith(_source) && now.difference(at) > _keep);
    return known ? fresh : const [];
  }
}
