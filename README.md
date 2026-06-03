# Parameterizable Circular Buffer FIFO (RTL-to-GDS)
<img width="2880" height="1800" alt="Screenshot from 2026-05-23 17-11-47" src="https://github.com/user-attachments/assets/6b636df0-49b3-4f89-8843-6b0c9cf62c08" />

## Specifications
**Inputs:**
| Signal   | Width | Description |
|----------|-------|-------------|
| `clk`    | 1     | Clock signal (positive edge-triggered) |
| `rst_n`  | 1     | Active-low synchronous reset |
| `wr_en`  | 1     | Write enable |
| `wr_data`| 32    | Write data (parameterizable) |
| `rd_en`  | 1     | Read enable |

**Outputs:**
| Signal    | Width | Description |
|-----------|-------|-------------|
| `rd_data` | 32    | Read data (registered) |
| `full`    | 1     | Full flag |
| `empty`   | 1     | Empty flag |
| `fill_level` | 5  | Current occupancy |

## Metrics
### Timing
- **Clock Period:** 8 ns
- **Critical Path Slack:** 2877 ps
- **Max Delay:** 4.976 ns
- **Timing Status:** ✓ All paths met

### Area
- **Total Area:** 71433.422 µm²
- **Cell Area:** 56858.816 µm²
- **Net Area:** 14574.606 µm²
- **Instance Count:** 875 cells

### Power (@ nominal conditions)
- **Total Power:** 4.179 mW
  - Internal Power: 3.665 mW (87.69%)
  - Switching Power: 0.514 mW (12.30%)
  - Leakage Power: 0.518 µW (0.01%)
- **Register Power:** 3.584 mW (85.75%)
- **Logic Power:** 0.204 mW (4.88%)
- **Clock Power:** 0.391 mW (9.36%)

## Tools & Technology
- **RTL Simulation:** Cadence Xcelium 25.13
- **Synthesis:** Cadence Genus 25.13
- **Place & Route:** Cadence Innovus 25.13
- **Technology:** SCL 180nm PDK
