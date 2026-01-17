const String = @import("lib.zig").String;
const Vec2 = @import("lib.zig").Vec2;
const Board = @import("board.zig").Board;

pub const Action = union(enum) {
	moveAction: MoveAction,
	captureAction: CaptureAction,

	fn move(fromPosition: Vec2, toPosition: Vec2) Action {
		return Action {
			.moveAction = MoveAction {
				.fromPosition = fromPosition,
				.toPosition = toPosition,
			},
		};
	}

	fn capture(fromPosition: Vec2, toPosition: Vec2, capturePosition: Vec2) Action {
		return Action {
			.captureAction = .{
				.capturePosition = capturePosition,
					.moveAction = MoveAction {
					.fromPosition = fromPosition,
					.toPosition = toPosition,
				},
			}
		};
	}

	fn applyTo(self: Action, board: *Board) void {
		switch (self) {
			inline else => |impl| return impl.applyTo(board),
		}
	}
};

const MoveAction = struct {
	fromPosition: Vec2,
	toPosition: Vec2,

	fn applyTo(self: MoveAction, board: *Board) void {
		board.movePiece(self.fromPosition, self.toPosition);
	}
};

const CaptureAction = struct {
	capturePosition: Vec2,
	move: MoveAction,

	fn applyTo(self: CaptureAction, board: *Board) void {
		board.removePieceAt(self.capturePosition);
		self.move.applyTo(board);
	}
};

