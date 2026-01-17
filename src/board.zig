
const std = @import("std");
const mem = @import("std").mem;
const String = @import("lib.zig").String;
const Vec2 = @import("lib.zig").Vec2;
const Zero = @import("lib.zig").ZeroVec2;
const Action = @import("action.zig").Action;

pub const NoneColor: String = "";

pub const PieceVariant = struct {
    name: String,
	minRange: u32 = 1,
	maxRange: u32,

	calculateMoves: *const fn (board: *const Board, fromPosition: Vec2) []Action,
};
const Piece = struct {
	variant: *const PieceVariant,
	color: String,
	direction: Vec2,

	fn isEmpty(self: Piece) bool {
		return self.variant == &NoneVariant;
	}
};

const NoneVariant = PieceVariant{
	.name = "None",
	.minRange = 0,
	.maxRange = 0,

	.calculateMoves = null,
};
const NonePiece = Piece{
	.variant = &NoneVariant,
	.color = NoneColor,
	.direction = Zero,
};

test "NonePiece is empty" {
	try std.testing.expect(NonePiece.isEmpty());
}

pub const Board = struct {

	width: usize,
	height: usize,

	grid: []Piece,

	fn init(comptime width: usize, comptime height: usize) Board {

		const size = comptime width * height;
		var grid = [_]Piece { NonePiece } ** size;

		return Board {
			.width = width,
			.height = height,

			.grid = grid[0..size]
		};
	}

	fn getIndex(self: Board, position: Vec2) usize {
		return position.y * self.width + position.x;
	}

	fn getPieceAt(self: Board, position: Vec2) Piece {
		return self.grid[self.getIndex(position)];
	}

	// Assumes placement is valid
	fn setPieceAt(self: *Board, position: Vec2, piece: Piece) void {
		self.grid[self.getIndex(position)] = piece;
	}

	fn removePieceAt(self: *Board, position: Vec2) void {
		self.grid[self.getIndex(position)] = NonePiece;
	}

	// Assumes move is valid
	fn movePiece(self: *Board, fromPosition: Vec2, toPosition: Vec2) void {
		const piece = self.getPieceAt(fromPosition);

		self.setPieceAt(fromPosition, NonePiece);
		self.setPieceAt(toPosition, piece);
	}
};

test "getIndex" {
	const board = Board.init(2, 2);

	try std.testing.expectEqual(0, board.getIndex(Vec2{.x=0,.y=0}));
	try std.testing.expectEqual(1, board.getIndex(Vec2{.x=1,.y=0}));
	try std.testing.expectEqual(2, board.getIndex(Vec2{.x=0,.y=1}));
	try std.testing.expectEqual(3, board.getIndex(Vec2{.x=1,.y=1}));
}

test "init board" {
	const board = Board.init(2, 2);
	try std.testing.expectEqual(4, board.grid.len);
}

test "board is empty" {
	const board = Board.init(2, 2);
	for (board.grid) |piece| {
		try std.testing.expect(piece.isEmpty());
	}
}

test "getPiece returns empty" {
	const board = Board.init(2, 2);
	const piece = board.getPieceAt(Vec2{.x=0,.y=0});
	try std.testing.expect(piece.isEmpty());
}

test "set piece" {
	var board = Board.init(2, 2);
	const variant = PieceVariant {
		.name = "Pawn",
		.maxRange = 1,
	};
	const piece: Piece = .{ .variant = &variant, .color = "Blue", .direction = Zero, };
	const pos: Vec2 = .{ .x = 1, .y = 1 };

	board.setPieceAt(pos, piece);

	const placed = board.getPieceAt(pos);

	try std.testing.expect(!placed.isEmpty());
}

test "move piece" {
	var board = Board.init(2, 2);
	const variant = PieceVariant {
		.name = "Pawn",
		.maxRange = 1,
	};
	const piece: Piece = .{ .variant = &variant, .color = "Blue", .direction = Zero, };
	const pos: Vec2 = .{ .x = 1, .y = 1 };
	const to: Vec2 = .{ .x = 0, .y = 0 };

	board.setPieceAt(pos, piece);

	board.movePiece(pos, to);

	const original = board.getPieceAt(pos);
	const moved = board.getPieceAt(to);

	try std.testing.expect(original.isEmpty());
	try std.testing.expect(moved.variant == &variant);
}
