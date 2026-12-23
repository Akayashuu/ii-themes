use std::f64::consts::{FRAC_PI_2, TAU};

use gtk4::prelude::*;
use gtk4::{Align, DrawingArea};

use super::chart::drawing;
use crate::portfolio::Position;
use crate::render::badge;

const SIZE: i32 = 86;
const THICKNESS: f64 = 11.0;
const GAP: f64 = 0.04;
const GREY: (f64, f64, f64) = (0.5, 0.5, 0.5);

struct Slice {
    share: f64,
    color: (f64, f64, f64),
}

impl Slice {
    fn of(position: &Position) -> Self {
        Self {
            share: position.share.clamp(0.0, 1.0),
            color: rgb(&position.color),
        }
    }
}

pub(super) fn donut(positions: &[Position]) -> DrawingArea {
    let slices: Vec<Slice> = positions.iter().map(Slice::of).collect();
    let area = drawing(SIZE, SIZE, move |ctx, (width, height)| {
        paint_ring(ctx, width.min(height), &slices)
    });
    area.set_valign(Align::Center);
    area
}

fn paint_ring(ctx: &cairo::Context, size: f64, slices: &[Slice]) -> Result<(), cairo::Error> {
    let center = size / 2.0;
    let radius = center - 8.0;
    ctx.set_line_width(THICKNESS);
    ctx.set_source_rgba(0.5, 0.5, 0.5, 0.14);
    ctx.arc(center, center, radius, 0.0, TAU);
    ctx.stroke()?;

    ctx.set_line_cap(cairo::LineCap::Round);
    let mut start = -FRAC_PI_2;
    for slice in slices {
        let sweep = slice.share * TAU;
        let (red, green, blue) = slice.color;
        ctx.set_source_rgb(red, green, blue);
        ctx.arc(
            center,
            center,
            radius,
            start,
            start + (sweep - GAP).max(0.01),
        );
        ctx.stroke()?;
        start += sweep;
    }
    Ok(())
}

fn rgb(color: &str) -> (f64, f64, f64) {
    let channel = |byte: u8| f64::from(byte) / 255.0;
    badge::components(color).map_or(GREY, |(red, green, blue)| {
        (channel(red), channel(green), channel(blue))
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn an_unreadable_colour_yields_a_grey() {
        assert_eq!(rgb("#ffffff"), (1.0, 1.0, 1.0));
        assert_eq!(rgb("#000000"), (0.0, 0.0, 0.0));
        assert_eq!(rgb("blue"), GREY);
    }
}
