import 'dart:math' as math;

import 'package:flutter/material.dart';

/// One entry in a [BentoGrid], with the number of grid cells it occupies.
class BentoItem {
  const BentoItem({
    required this.child,
    this.columnSpan = 1,
    this.rowSpan = 1,
  });

  final Widget child;

  /// Cells wide. Clamped to the grid's column count at layout time, so an
  /// item can never be wider than the grid it is placed in.
  final int columnSpan;

  /// Cells tall.
  final int rowSpan;
}

/// A tile placed at a concrete position by [BentoGrid._pack].
class _PlacedItem {
  const _PlacedItem({
    required this.item,
    required this.row,
    required this.col,
    required this.width,
    required this.height,
  });

  final BentoItem item;
  final int row;
  final int col;
  final int width;
  final int height;
}

/// A bento-style grid: uniform cells, tiles that may span several of them.
///
/// Items are packed into the first free position that fits, scanning left to
/// right and top to bottom. That means a wide tile which does not fit beside
/// its neighbour moves down a row, and the smaller tiles that follow it back-
/// fill the gap it left — so the grid stays dense instead of leaving the
/// ragged empty cells a plain wrap would.
///
/// Laid out with a [Stack] of [Positioned] children over a fixed cell size,
/// which keeps every tile's height exact and independent of its content.
class BentoGrid extends StatelessWidget {
  const BentoGrid({
    super.key,
    required this.items,
    required this.columns,
    required this.cellHeight,
    this.spacing = 14,
  });

  final List<BentoItem> items;

  /// Number of columns; supplied by the caller from the current breakpoint.
  final int columns;

  /// Height of a single cell. A tile spanning two rows is twice this plus the
  /// spacing between them.
  final double cellHeight;

  final double spacing;

  /// Places every item and reports how many rows the result needs.
  static (List<_PlacedItem>, int) _pack(List<BentoItem> items, int columns) {
    final List<List<bool>> occupied = <List<bool>>[];

    void ensureRows(int count) {
      while (occupied.length < count) {
        occupied.add(List<bool>.filled(columns, false));
      }
    }

    bool fits(int row, int col, int w, int h) {
      ensureRows(row + h);
      for (int r = row; r < row + h; r++) {
        for (int c = col; c < col + w; c++) {
          if (occupied[r][c]) return false;
        }
      }
      return true;
    }

    void occupy(int row, int col, int w, int h) {
      ensureRows(row + h);
      for (int r = row; r < row + h; r++) {
        for (int c = col; c < col + w; c++) {
          occupied[r][c] = true;
        }
      }
    }

    final List<_PlacedItem> placed = <_PlacedItem>[];

    for (final BentoItem item in items) {
      final int w = math.min(item.columnSpan, columns);
      final int h = math.max(1, item.rowSpan);

      int row = 0;
      bool done = false;
      while (!done) {
        for (int col = 0; col + w <= columns; col++) {
          if (fits(row, col, w, h)) {
            occupy(row, col, w, h);
            placed.add(
              _PlacedItem(item: item, row: row, col: col, width: w, height: h),
            );
            done = true;
            break;
          }
        }
        row++;
      }
    }

    return (placed, occupied.length);
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final int cols = math.max(1, columns);
    final (List<_PlacedItem> placed, int rows) = _pack(items, cols);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double cellWidth =
            (constraints.maxWidth - spacing * (cols - 1)) / cols;

        double spanWidth(int n) => cellWidth * n + spacing * (n - 1);
        double spanHeight(int n) => cellHeight * n + spacing * (n - 1);

        return SizedBox(
          height: spanHeight(rows),
          child: Stack(
            children: <Widget>[
              for (final _PlacedItem p in placed)
                Positioned(
                  left: p.col * (cellWidth + spacing),
                  top: p.row * (cellHeight + spacing),
                  width: spanWidth(p.width),
                  height: spanHeight(p.height),
                  child: p.item.child,
                ),
            ],
          ),
        );
      },
    );
  }
}
