use std::cell::Cell;
use std::f64::consts::TAU;
use std::rc::Rc;

use gtk4::glib::WeakRef;
use gtk4::prelude::*;

use super::hover::sample_at;
use crate::numeric::to_f64;
use crate::render::braille;
use crate::report::Report;

pub(super) const CHART_WIDTH: i32 = 540;
pub(super) const CHART_HEIGHT: i32 = 230;

const GRID_LINES: i32 = 4;
const INSET: f64 = 3.0;
const RISING: Rgb = (0.18, 0.75, 0.44);
const FALLING: Rgb = (0.90, 0.28, 0.30);

type Rgb = (f64, f64, f64);
type Point = (f64, f64);

pub(super) type Hover = Rc<Cell<Option<f64>>>;

#[derive(Debug, Clone)]
pub(super) struct Curve {
    pub(super) samples: Vec<f64>,
    pub(super) color: Rgb,
}

impl Curve {
    pub(super) fn new(points: &[f64], change: f64) -> Self {
        Self {
            samples: points
                .iter()
                .copied()
                .filter(|value| value.is_finite())
                .collect(),
            color: if change >= 0.0 { RISING } else { FALLING },
        }
    }

    pub(super) fn is_drawable(&self) -> bool {
        self.samples.len() >= 2
    }
}

pub(super) fn sparkline(curve: Curve, width: i32, height: i32) -> gtk4::DrawingArea {
    drawing(width, height, move |ctx, size| {
        Frame::new(ctx, &curve, size).map_or(Ok(()), |frame| {
            frame.fill()?;
            frame.stroke(1.4)
        })
    })
}

pub(super) fn chart(curve: Curve, hover: Hover) -> gtk4::DrawingArea {
    drawing(CHART_WIDTH, CHART_HEIGHT, move |ctx, size| {
        draw_chart(ctx, &curve, size, hover.get())
    })
}

pub(super) fn draw_chart(
    ctx: &cairo::Context,
    curve: &Curve,
    size: (f64, f64),
    hover: Option<f64>,
) -> Result<(), cairo::Error> {
    let Some(frame) = Frame::new(ctx, curve, size) else {
        return Ok(());
    };
    frame.grid()?;
    frame.fill()?;
    frame.stroke(2.0)?;
    if let Some(ratio) = hover {
        frame.crosshair(ratio)?;
    }
    frame.last_point()
}

pub(super) fn drawing(
    width: i32,
    height: i32,
    draw: impl Fn(&cairo::Context, (f64, f64)) -> Result<(), cairo::Error> + 'static,
) -> gtk4::DrawingArea {
    let area = gtk4::DrawingArea::new();
    area.set_content_width(width);
    area.set_content_height(height);
    let widget = area.downgrade();
    area.set_draw_func(move |_, ctx, drawn_width, drawn_height| {
        let outcome = draw(ctx, (f64::from(drawn_width), f64::from(drawn_height)));
        report_frame(&widget, outcome);
    });
    area
}

fn report_frame(widget: &WeakRef<gtk4::DrawingArea>, outcome: Result<(), cairo::Error>) {
    let Some(area) = widget.upgrade() else {
        return;
    };
    match outcome {
        Ok(()) => area.set_tooltip_text(None),
        Err(failure) => area.set_tooltip_text(Some(&Report(&failure).to_string())),
    }
}

struct Frame<'draw> {
    ctx: &'draw cairo::Context,
    line: Vec<Point>,
    color: Rgb,
    width: f64,
    height: f64,
}

impl<'draw> Frame<'draw> {
    fn new(ctx: &'draw cairo::Context, curve: &Curve, (width, height): (f64, f64)) -> Option<Self> {
        if !curve.is_drawable() {
            return None;
        }
        let (min, max) = braille::bounds(&curve.samples);
        let step = width / to_f64(curve.samples.len().saturating_sub(1));
        let line = curve
            .samples
            .iter()
            .enumerate()
            .map(|(index, value)| {
                let depth = 1.0 - ((value - min) / (max - min)).clamp(0.0, 1.0);
                (to_f64(index) * step, INSET + depth * plot_height(height))
            })
            .collect();
        Some(Self {
            ctx,
            line,
            color: curve.color,
            width,
            height,
        })
    }

    fn grid(&self) -> Result<(), cairo::Error> {
        self.ctx.set_source_rgba(0.5, 0.5, 0.5, 0.18);
        self.ctx.set_line_width(1.0);
        for line in 0..=GRID_LINES {
            let ratio = f64::from(line) / f64::from(GRID_LINES);
            let pos_y = (INSET + ratio * plot_height(self.height)).round() + 0.5;
            self.ctx.move_to(0.0, pos_y);
            self.ctx.line_to(self.width, pos_y);
        }
        self.ctx.stroke()
    }

    fn fill(&self) -> Result<(), cairo::Error> {
        let (red, green, blue) = self.color;
        self.ctx.move_to(0.0, self.height);
        self.trace();
        self.ctx.line_to(self.width, self.height);
        self.ctx.close_path();
        let gradient = cairo::LinearGradient::new(0.0, 0.0, 0.0, self.height);
        gradient.add_color_stop_rgba(0.0, red, green, blue, 0.32);
        gradient.add_color_stop_rgba(1.0, red, green, blue, 0.0);
        self.ctx.set_source(&gradient)?;
        self.ctx.fill()
    }

    fn stroke(&self, thickness: f64) -> Result<(), cairo::Error> {
        self.trace();
        self.paint_with(1.0);
        self.ctx.set_line_width(thickness);
        self.ctx.set_line_join(cairo::LineJoin::Round);
        self.ctx.set_line_cap(cairo::LineCap::Round);
        self.ctx.stroke()
    }

    fn crosshair(&self, ratio: f64) -> Result<(), cairo::Error> {
        let Some(&(pos_x, pos_y)) = self.line.get(sample_at(self.line.len(), ratio)) else {
            return Ok(());
        };
        self.ctx.set_source_rgba(0.6, 0.6, 0.6, 0.45);
        self.ctx.set_line_width(1.0);
        self.ctx.move_to(pos_x.round() + 0.5, 0.0);
        self.ctx.line_to(pos_x.round() + 0.5, self.height);
        self.ctx.stroke()?;
        self.disc((pos_x, pos_y), 3.4, 1.0)
    }

    fn last_point(&self) -> Result<(), cairo::Error> {
        let Some(&(pos_x, pos_y)) = self.line.last() else {
            return Ok(());
        };
        let center = (pos_x.min(self.width - 4.0), pos_y);
        self.disc(center, 6.0, 0.25)?;
        self.disc(center, 2.6, 1.0)
    }

    fn trace(&self) {
        for (pos_x, pos_y) in &self.line {
            self.ctx.line_to(*pos_x, *pos_y);
        }
    }

    fn disc(&self, (pos_x, pos_y): Point, radius: f64, alpha: f64) -> Result<(), cairo::Error> {
        self.paint_with(alpha);
        self.ctx.arc(pos_x, pos_y, radius, 0.0, TAU);
        self.ctx.fill()
    }

    fn paint_with(&self, alpha: f64) {
        let (red, green, blue) = self.color;
        self.ctx.set_source_rgba(red, green, blue, alpha);
    }
}

fn plot_height(height: f64) -> f64 {
    (height - INSET * 2.0).max(1.0)
}
