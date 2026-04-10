class TimeUtils {
  static String formatMs(int ms) {
    if (ms < 0) return "--:--.--";
    
    final duration = Duration(milliseconds: ms);
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String threeDigits(int n) => n.toString().padLeft(3, "0");
    
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    final millis = threeDigits(duration.inMilliseconds.remainder(1000));
    
    // Using just MM:SS.ms as requested
    return "$minutes:$seconds.$millis";
  }
}
