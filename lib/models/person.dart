/// Someone in Jira. The id is missing when Jira did not say who they are.
class Person {
  final String name;
  final String? accountId;

  const Person({required this.name, this.accountId});
}
