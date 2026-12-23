use std::fs::{self, File};
use std::iter;
use std::path::PathBuf;

use super::chart::{CHART_HEIGHT, CHART_WIDTH, Curve, draw_chart};
use super::error::PopupError;
use crate::model::Range;
use crate::numeric::to_f64;
use crate::paths;

const PNG_SCALE: i32 = 2;

pub(super) type Exported = Result<PathBuf, PopupError>;

pub(super) struct Export {
    pub(super) curve: Curve,
    pub(super) symbol: String,
    pub(super) range: Range,
}

impl Export {
    pub(super) fn png(&self) -> Exported {
        let path = self.path("png")?;
        let surface = self.image()?;
        let mut file = File::create(&path).map_err(|source| PopupError::Export {
            path: path.clone(),
            source,
        })?;
        match surface.write_to_png(&mut file) {
            Ok(()) => Ok(path),
            Err(source) => Err(PopupError::Png { path, source }),
        }
    }

    pub(super) fn csv(&self) -> Exported {
        let path = self.path("csv")?;
        match fs::write(&path, self.table()) {
            Ok(()) => Ok(path),
            Err(source) => Err(PopupError::Export { path, source }),
        }
    }

    fn path(&self, extension: &str) -> Exported {
        let name = format!(
            "cryptobar-{}-{}.{extension}",
            self.symbol,
            self.range.slug()
        );
        Ok(paths::export_dir()?.join(name))
    }

    fn image(&self) -> Result<cairo::ImageSurface, cairo::Error> {
        let width = CHART_WIDTH.saturating_mul(PNG_SCALE);
        let height = CHART_HEIGHT.saturating_mul(PNG_SCALE);
        let surface = cairo::ImageSurface::create(cairo::Format::ARgb32, width, height)?;
        let ctx = cairo::Context::new(&surface)?;
        ctx.set_source_rgb(0.07, 0.08, 0.10);
        ctx.paint()?;
        let size = (f64::from(width), f64::from(height));
        draw_chart(&ctx, &self.curve, size, None)?;
        Ok(surface)
    }

    fn table(&self) -> String {
        let samples = &self.curve.samples;
        let last = samples.len().saturating_sub(1);
        iter::once("index,age_minutes,price\n".to_owned())
            .chain(samples.iter().enumerate().map(|(index, price)| {
                let behind = to_f64(last.saturating_sub(index)) / to_f64(last.max(1));
                let age = behind * self.range.span_minutes();
                format!("{index},{age:.0},{price}\n")
            }))
            .collect()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_table_dates_each_price_back_from_now() {
        let export = Export {
            curve: Curve::new(&[10.0, 20.0, 30.0], 20.0),
            symbol: "BTC".to_owned(),
            range: Range::H1,
        };
        assert_eq!(
            export.table(),
            "index,age_minutes,price\n0,60,10\n1,30,20\n2,0,30\n"
        );
    }
}
