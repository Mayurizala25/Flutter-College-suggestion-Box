import 'admin/suggestion_model.dart';

class SuggestionService {
  static List<Suggestion> getSuggestions() {
    return [
      Suggestion(
        title: 'Extend library hours',
        author: 'Aarav',
        date: 'Apr 29, 2026',
        desc: 'Keep the library open until 10 PM during exam week.',
        status: 'Pending',
        category: 'Infrastructure',
      ),
      Suggestion(
        title: 'Add more projectors',
        author: 'Meera',
        date: 'Apr 28, 2026',
        desc: 'Some classrooms need better AV equipment for lectures.',
        status: 'Reviewed',
        category: 'Facilities',
      ),
      Suggestion(
        title: 'Install water refill station',
        author: 'Kabir',
        date: 'Apr 27, 2026',
        desc: 'A refill station near the canteen would help students a lot.',
        status: 'Resolved',
        category: 'Amenities',
      ),
    ];
  }
}
