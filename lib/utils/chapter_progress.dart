import 'package:anymex/database/isar_models/chapter.dart';

/// How much of a single chapter has been read, as 0.0 - 1.0.
///
/// Scroll offset is preferred because it is the most precise; page counts are
/// only used when there is more than one page (a one-page chapter has no
/// meaningful "progress" and must not look finished just from being opened).
double chapterProgressFraction(Chapter? chapter) {
  if (chapter == null) return 0.0;

  final maxOffset = chapter.maxOffset;
  final currentOffset = chapter.currentOffset;
  if (maxOffset != null && maxOffset > 0 && currentOffset != null) {
    return (currentOffset / maxOffset).clamp(0.0, 1.0);
  }

  final totalPages = chapter.totalPages;
  final pageNumber = chapter.pageNumber;
  if (totalPages != null && totalPages > 1 && pageNumber != null) {
    return (pageNumber / totalPages).clamp(0.0, 1.0);
  }

  return 0.0;
}

/// Whether [chapter] has actually been read to the end.
///
/// Only the true end counts: the bottom of the chapter or its last page.
/// Merely opening a chapter records page 1 / offset 0 (and page mode can
/// briefly report a single page before layout), so partial positions must
/// never be treated as complete - otherwise the "continue reading" entry
/// silently advances to the next chapter.
bool isChapterReadComplete(Chapter? chapter) {
  if (chapter == null) return false;

  final maxOffset = chapter.maxOffset;
  final currentOffset = chapter.currentOffset;
  if (maxOffset != null && maxOffset > 0 && currentOffset != null) {
    // A couple of pixels of tolerance: the last page rarely lands exactly on
    // maxScrollExtent.
    return currentOffset >= maxOffset - 2;
  }

  final totalPages = chapter.totalPages;
  final pageNumber = chapter.pageNumber;
  return totalPages != null &&
      totalPages > 1 &&
      pageNumber != null &&
      pageNumber >= totalPages;
}
