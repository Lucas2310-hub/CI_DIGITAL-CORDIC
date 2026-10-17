
// cordic_reference_model.sv - incluir antes do scoreboard
package cordic_reference_model;
  typedef struct {
    longint signed x, y, z;
  } cordic_fixed_result_t;

  typedef struct {
    real x, y, z;
    bit valid;
  } cordic_real_result_t;

  // Tabela original do Octave/TCL: indice j corresponde a atanh(2^-j).
  function automatic real cordic_atanh(input int j);
    case (j)
      1: return 0.549306144334055;
      2: return 0.255412811882995;
      3: return 0.125657214140453;
      4: return 0.062581571477003;
      5: return 0.031260178490667;
      6: return 0.0156262717520522;
      7: return 0.00781265895154042;
      8: return 0.00390626986839683;
      9: return 0.00195312748353255;
      10: return 0.000976562810441036;
      11: return 0.000488281288805113;
      12: return 0.000244140629850639;
      13: return 0.00012207031310633;
      14: return 6.10351563257912e-005;
      15: return 3.05175781344739e-005;
      16: return 1.52587890636842e-005;
      17: return 7.62939453139803e-006;
      18: return 3.8146972656435e-006;
      19: return 1.90734863281481e-006;
      20: return 9.53674316406539e-007;
      21: return 4.76837158203161e-007;
      22: return 2.38418579101567e-007;
      23: return 1.19209289550782e-007;
      24: return 5.96046447753907e-008;
      25: return 2.98023223876953e-008;
      26: return 1.49011611938477e-008;
      27: return 7.45058059692383e-009;
      28: return 3.72529029846191e-009;
      default: return 0.0;
    endcase
  endfunction

  // Angulo da microiteracao circular (em radianos).
  function automatic real cordic_atan(input int j);
    return $atan(2.0 ** (-j));
  endfunction

  // Normaliza um inteiro ao complemento de dois com 'width' bits.
  // Reproduz wrap-around, sem saturacao.
  function automatic longint signed cordic_wrap(
      input longint signed v, input int width);
    int shift;
    shift = 64 - width;
    return (v <<< shift) >>> shift;
  endfunction

  // Arredondamento do TCL: round(value * 2^FW), constantes positivas.
  function automatic longint signed cordic_sigma(
      input int j, input int fw, input int width, input bit mode = 0);
    real q;
    q = $floor((mode ? cordic_atan(j) : cordic_atanh(j)) * (2.0 ** fw) + 0.5);
    return cordic_wrap(longint'(q), width);
  endfunction

  // Uma microiteracao; j e o indice de deslocamento usado pela DUT.
  function automatic cordic_fixed_result_t cordic_step(
      input cordic_fixed_result_t state,
      input int j, input int fw, input int width, input bit mode = 0);
    cordic_fixed_result_t next_state;
    longint signed sigma, dx, dy;
    sigma = cordic_sigma(j, fw, width, mode);
    dx = state.y >>> j;
    dy = state.x >>> j;
    if (state.y < 0) begin
      next_state.x = cordic_wrap(mode ? state.x - dx : state.x + dx, width);
      next_state.y = cordic_wrap(state.y + dy, width);
      next_state.z = cordic_wrap(state.z - sigma, width);
    end else begin
      next_state.x = cordic_wrap(mode ? state.x + dx : state.x - dx, width);
      next_state.y = cordic_wrap(state.y - dy, width);
      next_state.z = cordic_wrap(state.z + sigma, width);
    end
    return next_state;
  endfunction

  function automatic cordic_fixed_result_t cordic_reference(
      input longint signed x0, y0, z0,
      input int width, fw, iterations, input bit mode = 0);
    cordic_fixed_result_t state;
    int i, j;
    state.x = cordic_wrap(x0, width);
    state.y = cordic_wrap(y0, width);
    state.z = cordic_wrap(z0, width);

    // DUT circular: indices 0..iterations-1.
    // DUT hyperbolic: indices 1..iterations, with repeats at 4 and 13.
    for (i = 0; i < iterations; i++) begin
      j = mode ? i : i + 1;
      state = cordic_step(state, j, fw, width, mode);
      if (!mode && ((j == 4) || (j == 13)))
        state = cordic_step(state, j, fw, width, mode);
    end
    return state;
  endfunction

  // Alcance angular idealizado usando os mesmos indices da DUT.
  function automatic real cordic_angle_limit(
      input int iterations, input bit mode = 0);
    real limit_angle;
    int i, j;
    limit_angle = 0.0;
    for (i = 0; i < iterations; i++) begin
      j = mode ? i : i + 1;
      limit_angle += mode ? cordic_atan(j) : cordic_atanh(j);
      if (!mode && ((j == 4) || (j == 13)))
        limit_angle += cordic_atanh(j);
    end
    return limit_angle;
  endfunction

  // Referencia matematica dos modos de vetorizacao.
  // Hiperbolico: x0 > 0, |y0| < x0; circular: x0 > 0.
  // Ambos requerem angulo dentro do alcance iterativo.
  function automatic cordic_real_result_t cordic_theoretical(
      input real x0, y0, z0, input int iterations, input bit mode = 0);
    cordic_real_result_t result;
    real ratio, angle, gain;
    int i, j;
    result = '{default:0};
    if (mode) begin
      // Vetorizacao circular: angulo em radianos, para x0 positivo.
      if (x0 <= 0.0)
        return result;
      angle = $atan(y0 / x0);
    end else begin
      if (x0 <= 0.0 || y0 >= x0 || y0 <= -x0)
        return result;
      ratio = y0 / x0;
      angle = 0.5 * $ln((1.0 + ratio) / (1.0 - ratio));
    end
    if ((angle > cordic_angle_limit(iterations, mode)) ||
        (angle < -cordic_angle_limit(iterations, mode)))
      return result;
    gain = 1.0;
    for (i = 0; i < iterations; i++) begin
      j = mode ? i : i + 1;
      if (mode)
        gain *= $sqrt(1.0 + (2.0 ** (-2*j)));
      else begin
        gain *= $sqrt(1.0 - (2.0 ** (-2*j)));
        if ((j == 4) || (j == 13))
          gain *= $sqrt(1.0 - (2.0 ** (-2*j)));
      end
    end
    result.x = mode ? gain * $sqrt(x0*x0 + y0*y0)
                    : gain * $sqrt(x0*x0 - y0*y0);
    result.y = 0.0;
    result.z = z0 + angle;
    result.valid = 1;
    return result;
  endfunction
endpackage
