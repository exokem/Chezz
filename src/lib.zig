
const std = @import("std");
const builtin = @import("builtin");

pub const String = [:0]const u8;

pub const Vec2 = struct {
    x: i32,
    y: i32,

	fn add(self: Vec2, other: Vec2) Vec2 {
		return Vec2 {
			.x = self.x + other.x,
			.y = self.y + other.y,
		};
	}

	fn multiplyScalar(self: Vec2, scalar: i32) Vec2 {
		return Vec2 {
			.x = self.x * scalar,
			.y = self.y * scalar,
		};
	}
};

pub const ZeroVec2 = Vec2 {.x = 0, .y = 0};

const Orientation = enum(u4) {
	// Layout: SIGN X SIGN Y

	// x: 0, y: -1
	up = 0b0011,

	// x: 0, y: 1
	down = 0b0001,

	// x: 1, y: 0
	right = 0b0100,

	// x: -1, y: 0
	left = 0b1100,

	// up_right = 0b0011 | 0b0100,
	// up_left = 0b0011 | 0b1100,

	// down_right = 0b0001 | 0b0100,
	// down_left = 0b0001 | 0b1100,

	fn asVec(self: Orientation) Vec2 {

		const val = @intFromEnum(self);

		const xu: u2 = @truncate(val >> 2);
		const yu: u2 = @truncate(val & 0b0011);

		const x: i2 = @bitCast(xu);
		const y: i2 = @bitCast(yu);

		return Vec2 {
			.x = x,
			.y = y,
		};
	}
};

const test_vec = if (builtin.is_test) struct {
	pub fn expectVec(actual: Vec2, expectX: i32, expectY: i32) bool {
		return actual.x == expectX and actual.y == expectY;
	}
};

test "orientation vectors" {
	try std.testing.expect(test_vec.expectVec(Orientation.up.asVec(), 0, -1));
	try std.testing.expect(test_vec.expectVec(Orientation.down.asVec(), 0, 1));
	try std.testing.expect(test_vec.expectVec(Orientation.left.asVec(), -1, 0));
	try std.testing.expect(test_vec.expectVec(Orientation.right.asVec(), 1, 0));

	// try std.testing.expect(test_vec.expectVec(Orientation.up_right.asVec(), 1, -1));
	// try std.testing.expect(test_vec.expectVec(Orientation.up_left.asVec(), -1, -1));
	// try std.testing.expect(test_vec.expectVec(Orientation.down_right.asVec(), 1, 1));
	// try std.testing.expect(test_vec.expectVec(Orientation.down_left.asVec(), -1, 1));
}