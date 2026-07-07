
class TextUtils {

  static String capitalizeWords(String text) {

    if (text.trim().isEmpty) {
      return text;
    }

    return text
        .trim()
        .split(' ')
        .map((word) {

          if (word.isEmpty) return word;

          return word[0].toUpperCase() +
              word.substring(1).toLowerCase();

        })
        .join(' ');
  }
}