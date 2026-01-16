
pub const String = [:0]const u8;

pub const Vec2 = struct {
    x: u32,
    y: u32,
};

pub const ZeroVec2 = Vec2 {.x = 0, .y = 0};