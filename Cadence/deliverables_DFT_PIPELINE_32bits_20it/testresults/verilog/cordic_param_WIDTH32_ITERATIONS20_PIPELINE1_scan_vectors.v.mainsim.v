//***************************************************************************//
//                           VERILOG MAINSIM FILE                            //
// Modus(TM) DFT Software Solution, Version 25.12-s004_1, built Jan 28 2026  //
//***************************************************************************//
//                                                                           //
//  FILE CREATED..............November 21, 2026 at 23:07:32                  //
//                                                                           //
//  PROJECT NAME..............deliverables                                   //
//                                                                           //
//  TESTMODE..................FULLSCAN                                       //
//                                                                           //
//  INEXPERIMENT..............cordic_param_WIDTH32_ITERATIONS20_PIPELINE1_sca//
//                                                                           //
//  TDR.......................dummy.tdr                                      //
//                                                                           //
//  TEST PERIOD...............80.000   TEST TIME UNITS...........ns          //
//  TEST PULSE WIDTH..........8.000                                          //
//  TEST STROBE OFFSET........72.000   TEST STROBE TYPE..........edge        //
//  TEST BIDI OFFSET..........0.000                                          //
//  TEST PI OFFSET............0.000    X VALUE...................X           //
//                                                                           //
//  SCAN FORMAT...............serial   SCAN OVERLAP..............yes         //
//  SCAN PERIOD...............80.000   SCAN TIME UNITS...........ns          //
//  SCAN PULSE WIDTH..........8.000                                          //
//  SCAN STROBE OFFSET........8.000    SCAN STROBE TYPE..........edge        //
//  SCAN BIDI OFFSET..........0.000                                          //
//  SCAN PI OFFSET............0.000    X VALUE...................X           //
//                                                                           //
//                                                                           //
//   Individually set PIs                                                    //
//  "clk" (PI # 2)                                                           //
//  TEST OFFSET...............0.000                                          //
//  SCAN OFFSET...............16.000   PULSE WIDTH...............8.000       //
//                                                                           //
//  Active TESTMODEs TM = 1 ..FULLSCAN                                       //
//                                                                           //
//***************************************************************************//

// Command Line: write_vectors -WORKDIR /prj/ci/workarea/aluno16/projetos/cordic_param/backend/synthesis/deliverables -TESTMODE FULLSCAN -INEXPERIMENT cordic_param_WIDTH32_ITERATIONS20_PIPELINE1_scan -language verilog -outputfilename cordic_param_WIDTH32_ITERATIONS20_PIPELINE1_scan_vectors.v -scanformat serial

  `timescale 1 ns / 1 ps

  module deliverables_FULLSCAN_cordic_param_WIDTH32_ITERATIONS20_PIPELINE1_scan ;

//***************************************************************************//
//                DEFINE VARIABLES FOR ALL PRIMARY I/O PORTS                 //
//***************************************************************************//

  reg [1:102] stim_PIs;   
  reg [1:102] part_PIs;   

  reg [1:102] stim_CIs;   

  reg [1:98] meas_POs;   
  wire [1:98] part_POs;   

//***************************************************************************//
//                   DEFINE VARIABLES FOR ALL SHIFT CHAINS                   //
//***************************************************************************//

  reg [1:1959] stim_CR_1;   

  reg [1:1959] meas_OR_1;   


//***************************************************************************//
//                             OTHER DEFINITIONS                             //
//***************************************************************************//

  integer  CYCLE, SCANCYCLE, SERIALCYCLE, PInum, POnum, ORnum, MODENUM, EXPNUM, SCANOPNUM, SEQNUM, TASKNUM, START, NUM_SHIFTS, MultiShift, maxMultiShifts, MultiShiftsLeft, forcePointStart, forcePoint, SCANNUM, FREQNUM ; 
  integer  CMD, DATAID, SAVEID, TID, num_files, rc_read, repeat_depth, repeat_heart, MAX, FAILSETID, DIAG_DATAID; 
  integer  test_num, test_num_prev, failed_test_num, num_tests, num_failed_tests, total_num_tests, total_num_failed_tests, total_cycles, scan_num, overlap; 
  integer  repeat_num  [1:15]; 
  integer  num_repeats [1:15]; 
  reg      [1:8185] name_POs [1:98]; 
  reg      [130:0] good_compares, miscompares, miscompare_limit, total_good_compares, total_miscompares, measure_current; 
  reg      [63:0] start_of_repeat [1:15]; 
  reg      [63:0] start_of_current_line, fseek_offset; 
  reg      [130:0] line_number, save_line_number; 
  reg      count_cycles, sim_trace, sim_heart, sim_range, sim_range_measure, failset, global_term, sim_debug, sim_more_debug, diag_debug; 
  reg      [1:800] PATTERN, pattern, TESTFILE, INITFILE, SOD, EOD, eventID, DIAG_DEBUG_FILE; 
  reg      [1:8184] DATAFILE, SAVEFILE, COMMENT, FAILSET; 
  reg      [1:4096] PROCESSNAME; 

//***************************************************************************//
//        INSTANTIATE THE STRUCTURE AND CONNECT TO VERILOG VARIABLES         //
//***************************************************************************//

  cordic_param_WIDTH32_ITERATIONS20_PIPELINE1
    cordic_param_WIDTH32_ITERATIONS20_PIPELINE1_inst (
      .clk      ( part_PIs[0002] ),      // pinName = clk;  tf = -ES  ; testOffset = 0.000000;  scanOffset = 16.000000;  
      .reset    ( part_PIs[0004] ),      // pinName = reset;  tf = -SC  ; testOffset = 0.000000;  scanOffset = 0.000000;  
      .start    ( part_PIs[0006] ),      // pinName = start; testOffset = 0.000000;  scanOffset = 0.000000;  
      .mode     ( part_PIs[0003] ),      // pinName = mode; testOffset = 0.000000;  scanOffset = 0.000000;  
      .x        ({part_PIs[0031]  ,      // pinName = x[31]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0030]  ,      // pinName = x[30]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0028]  ,      // pinName = x[29]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0027]  ,      // pinName = x[28]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0026]  ,      // pinName = x[27]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0025]  ,      // pinName = x[26]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0024]  ,      // pinName = x[25]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0023]  ,      // pinName = x[24]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0022]  ,      // pinName = x[23]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0021]  ,      // pinName = x[22]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0020]  ,      // pinName = x[21]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0019]  ,      // pinName = x[20]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0017]  ,      // pinName = x[19]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0016]  ,      // pinName = x[18]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0015]  ,      // pinName = x[17]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0014]  ,      // pinName = x[16]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0013]  ,      // pinName = x[15]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0012]  ,      // pinName = x[14]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0011]  ,      // pinName = x[13]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0010]  ,      // pinName = x[12]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0009]  ,      // pinName = x[11]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0008]  ,      // pinName = x[10]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0038]  ,      // pinName = x[9]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0037]  ,      // pinName = x[8]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0036]  ,      // pinName = x[7]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0035]  ,      // pinName = x[6]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0034]  ,      // pinName = x[5]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0033]  ,      // pinName = x[4]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0032]  ,      // pinName = x[3]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0029]  ,      // pinName = x[2]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0018]  ,      // pinName = x[1]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0007]}),      // pinName = x[0]; testOffset = 0.000000;  scanOffset = 0.000000;  
      .y        ({part_PIs[0063]  ,      // pinName = y[31]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0062]  ,      // pinName = y[30]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0060]  ,      // pinName = y[29]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0059]  ,      // pinName = y[28]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0058]  ,      // pinName = y[27]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0057]  ,      // pinName = y[26]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0056]  ,      // pinName = y[25]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0055]  ,      // pinName = y[24]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0054]  ,      // pinName = y[23]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0053]  ,      // pinName = y[22]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0052]  ,      // pinName = y[21]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0051]  ,      // pinName = y[20]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0049]  ,      // pinName = y[19]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0048]  ,      // pinName = y[18]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0047]  ,      // pinName = y[17]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0046]  ,      // pinName = y[16]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0045]  ,      // pinName = y[15]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0044]  ,      // pinName = y[14]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0043]  ,      // pinName = y[13]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0042]  ,      // pinName = y[12]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0041]  ,      // pinName = y[11]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0040]  ,      // pinName = y[10]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0070]  ,      // pinName = y[9]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0069]  ,      // pinName = y[8]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0068]  ,      // pinName = y[7]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0067]  ,      // pinName = y[6]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0066]  ,      // pinName = y[5]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0065]  ,      // pinName = y[4]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0064]  ,      // pinName = y[3]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0061]  ,      // pinName = y[2]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0050]  ,      // pinName = y[1]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0039]}),      // pinName = y[0]; testOffset = 0.000000;  scanOffset = 0.000000;  
      .z        ({part_PIs[0095]  ,      // pinName = z[31]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0094]  ,      // pinName = z[30]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0092]  ,      // pinName = z[29]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0091]  ,      // pinName = z[28]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0090]  ,      // pinName = z[27]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0089]  ,      // pinName = z[26]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0088]  ,      // pinName = z[25]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0087]  ,      // pinName = z[24]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0086]  ,      // pinName = z[23]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0085]  ,      // pinName = z[22]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0084]  ,      // pinName = z[21]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0083]  ,      // pinName = z[20]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0081]  ,      // pinName = z[19]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0080]  ,      // pinName = z[18]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0079]  ,      // pinName = z[17]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0078]  ,      // pinName = z[16]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0077]  ,      // pinName = z[15]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0076]  ,      // pinName = z[14]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0075]  ,      // pinName = z[13]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0074]  ,      // pinName = z[12]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0073]  ,      // pinName = z[11]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0072]  ,      // pinName = z[10]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0102]  ,      // pinName = z[9]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0101]  ,      // pinName = z[8]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0100]  ,      // pinName = z[7]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0099]  ,      // pinName = z[6]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0098]  ,      // pinName = z[5]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0097]  ,      // pinName = z[4]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0096]  ,      // pinName = z[3]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0093]  ,      // pinName = z[2]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0082]  ,      // pinName = z[1]; testOffset = 0.000000;  scanOffset = 0.000000;  
                  part_PIs[0071]}),      // pinName = z[0]; testOffset = 0.000000;  scanOffset = 0.000000;  
      .x_res    ({part_POs[0027]  ,      // pinName = x_res[31]; 
                  part_POs[0026]  ,      // pinName = x_res[30]; 
                  part_POs[0024]  ,      // pinName = x_res[29]; 
                  part_POs[0023]  ,      // pinName = x_res[28]; 
                  part_POs[0022]  ,      // pinName = x_res[27]; 
                  part_POs[0021]  ,      // pinName = x_res[26]; 
                  part_POs[0020]  ,      // pinName = x_res[25]; 
                  part_POs[0019]  ,      // pinName = x_res[24]; 
                  part_POs[0018]  ,      // pinName = x_res[23]; 
                  part_POs[0017]  ,      // pinName = x_res[22]; 
                  part_POs[0016]  ,      // pinName = x_res[21]; 
                  part_POs[0015]  ,      // pinName = x_res[20]; 
                  part_POs[0013]  ,      // pinName = x_res[19]; 
                  part_POs[0012]  ,      // pinName = x_res[18]; 
                  part_POs[0011]  ,      // pinName = x_res[17]; 
                  part_POs[0010]  ,      // pinName = x_res[16]; 
                  part_POs[0009]  ,      // pinName = x_res[15]; 
                  part_POs[0008]  ,      // pinName = x_res[14]; 
                  part_POs[0007]  ,      // pinName = x_res[13]; 
                  part_POs[0006]  ,      // pinName = x_res[12]; 
                  part_POs[0005]  ,      // pinName = x_res[11]; 
                  part_POs[0004]  ,      // pinName = x_res[10]; 
                  part_POs[0034]  ,      // pinName = x_res[9]; 
                  part_POs[0033]  ,      // pinName = x_res[8]; 
                  part_POs[0032]  ,      // pinName = x_res[7]; 
                  part_POs[0031]  ,      // pinName = x_res[6]; 
                  part_POs[0030]  ,      // pinName = x_res[5]; 
                  part_POs[0029]  ,      // pinName = x_res[4]; 
                  part_POs[0028]  ,      // pinName = x_res[3]; 
                  part_POs[0025]  ,      // pinName = x_res[2]; 
                  part_POs[0014]  ,      // pinName = x_res[1]; 
                  part_POs[0003]}),      // pinName = x_res[0]; 
      .y_res    ({part_POs[0059]  ,      // pinName = y_res[31]; 
                  part_POs[0058]  ,      // pinName = y_res[30]; 
                  part_POs[0056]  ,      // pinName = y_res[29]; 
                  part_POs[0055]  ,      // pinName = y_res[28]; 
                  part_POs[0054]  ,      // pinName = y_res[27]; 
                  part_POs[0053]  ,      // pinName = y_res[26]; 
                  part_POs[0052]  ,      // pinName = y_res[25]; 
                  part_POs[0051]  ,      // pinName = y_res[24]; 
                  part_POs[0050]  ,      // pinName = y_res[23]; 
                  part_POs[0049]  ,      // pinName = y_res[22]; 
                  part_POs[0048]  ,      // pinName = y_res[21]; 
                  part_POs[0047]  ,      // pinName = y_res[20]; 
                  part_POs[0045]  ,      // pinName = y_res[19]; 
                  part_POs[0044]  ,      // pinName = y_res[18]; 
                  part_POs[0043]  ,      // pinName = y_res[17]; 
                  part_POs[0042]  ,      // pinName = y_res[16]; 
                  part_POs[0041]  ,      // pinName = y_res[15]; 
                  part_POs[0040]  ,      // pinName = y_res[14]; 
                  part_POs[0039]  ,      // pinName = y_res[13]; 
                  part_POs[0038]  ,      // pinName = y_res[12]; 
                  part_POs[0037]  ,      // pinName = y_res[11]; 
                  part_POs[0036]  ,      // pinName = y_res[10]; 
                  part_POs[0066]  ,      // pinName = y_res[9]; 
                  part_POs[0065]  ,      // pinName = y_res[8]; 
                  part_POs[0064]  ,      // pinName = y_res[7]; 
                  part_POs[0063]  ,      // pinName = y_res[6]; 
                  part_POs[0062]  ,      // pinName = y_res[5]; 
                  part_POs[0061]  ,      // pinName = y_res[4]; 
                  part_POs[0060]  ,      // pinName = y_res[3]; 
                  part_POs[0057]  ,      // pinName = y_res[2]; 
                  part_POs[0046]  ,      // pinName = y_res[1]; 
                  part_POs[0035]}),      // pinName = y_res[0]; 
      .z_res    ({part_POs[0091]  ,      // pinName = z_res[31]; 
                  part_POs[0090]  ,      // pinName = z_res[30]; 
                  part_POs[0088]  ,      // pinName = z_res[29]; 
                  part_POs[0087]  ,      // pinName = z_res[28]; 
                  part_POs[0086]  ,      // pinName = z_res[27]; 
                  part_POs[0085]  ,      // pinName = z_res[26]; 
                  part_POs[0084]  ,      // pinName = z_res[25]; 
                  part_POs[0083]  ,      // pinName = z_res[24]; 
                  part_POs[0082]  ,      // pinName = z_res[23]; 
                  part_POs[0081]  ,      // pinName = z_res[22]; 
                  part_POs[0080]  ,      // pinName = z_res[21]; 
                  part_POs[0079]  ,      // pinName = z_res[20]; 
                  part_POs[0077]  ,      // pinName = z_res[19]; 
                  part_POs[0076]  ,      // pinName = z_res[18]; 
                  part_POs[0075]  ,      // pinName = z_res[17]; 
                  part_POs[0074]  ,      // pinName = z_res[16]; 
                  part_POs[0073]  ,      // pinName = z_res[15]; 
                  part_POs[0072]  ,      // pinName = z_res[14]; 
                  part_POs[0071]  ,      // pinName = z_res[13]; 
                  part_POs[0070]  ,      // pinName = z_res[12]; 
                  part_POs[0069]  ,      // pinName = z_res[11]; 
                  part_POs[0068]  ,      // pinName = z_res[10]; 
                  part_POs[0098]  ,      // pinName = z_res[9]; 
                  part_POs[0097]  ,      // pinName = z_res[8]; 
                  part_POs[0096]  ,      // pinName = z_res[7]; 
                  part_POs[0095]  ,      // pinName = z_res[6]; 
                  part_POs[0094]  ,      // pinName = z_res[5]; 
                  part_POs[0093]  ,      // pinName = z_res[4]; 
                  part_POs[0092]  ,      // pinName = z_res[3]; 
                  part_POs[0089]  ,      // pinName = z_res[2]; 
                  part_POs[0078]  ,      // pinName = z_res[1]; 
                  part_POs[0067]}),      // pinName = z_res[0]; 
      .finished ( part_POs[0001] ),      // pinName = finished; 
      .SE       ( part_PIs[0001] ),      // pinName = SE;  tf = +SE  ; testOffset = 0.000000;  scanOffset = 0.000000;  
      .scan_in  ( part_PIs[0005] ),      // pinName = scan_in;  tf =  SI  ; testOffset = 0.000000;  scanOffset = 0.000000;  
      .scan_out ( part_POs[0002] )     // pinName = scan_out;  tf =  SO  ; 
      );

//***************************************************************************//
//                        MAKE SOME OTHER CONNECTIONS                        //
//***************************************************************************//

  assign ( weak0, weak1 ) // Termination 
    part_POs [1] = global_term,     // pinName = finished; 
    part_POs [2] = global_term,     // pinName = scan_out;  tf =  SO  ; 
    part_POs [3] = global_term,     // pinName = x_res[0]; 
    part_POs [4] = global_term,     // pinName = x_res[10]; 
    part_POs [5] = global_term,     // pinName = x_res[11]; 
    part_POs [6] = global_term,     // pinName = x_res[12]; 
    part_POs [7] = global_term,     // pinName = x_res[13]; 
    part_POs [8] = global_term,     // pinName = x_res[14]; 
    part_POs [9] = global_term,     // pinName = x_res[15]; 
    part_POs [10] = global_term,     // pinName = x_res[16]; 
    part_POs [11] = global_term,     // pinName = x_res[17]; 
    part_POs [12] = global_term,     // pinName = x_res[18]; 
    part_POs [13] = global_term,     // pinName = x_res[19]; 
    part_POs [14] = global_term,     // pinName = x_res[1]; 
    part_POs [15] = global_term,     // pinName = x_res[20]; 
    part_POs [16] = global_term,     // pinName = x_res[21]; 
    part_POs [17] = global_term,     // pinName = x_res[22]; 
    part_POs [18] = global_term,     // pinName = x_res[23]; 
    part_POs [19] = global_term,     // pinName = x_res[24]; 
    part_POs [20] = global_term,     // pinName = x_res[25]; 
    part_POs [21] = global_term,     // pinName = x_res[26]; 
    part_POs [22] = global_term,     // pinName = x_res[27]; 
    part_POs [23] = global_term,     // pinName = x_res[28]; 
    part_POs [24] = global_term,     // pinName = x_res[29]; 
    part_POs [25] = global_term,     // pinName = x_res[2]; 
    part_POs [26] = global_term,     // pinName = x_res[30]; 
    part_POs [27] = global_term,     // pinName = x_res[31]; 
    part_POs [28] = global_term,     // pinName = x_res[3]; 
    part_POs [29] = global_term,     // pinName = x_res[4]; 
    part_POs [30] = global_term,     // pinName = x_res[5]; 
    part_POs [31] = global_term,     // pinName = x_res[6]; 
    part_POs [32] = global_term,     // pinName = x_res[7]; 
    part_POs [33] = global_term,     // pinName = x_res[8]; 
    part_POs [34] = global_term,     // pinName = x_res[9]; 
    part_POs [35] = global_term,     // pinName = y_res[0]; 
    part_POs [36] = global_term,     // pinName = y_res[10]; 
    part_POs [37] = global_term,     // pinName = y_res[11]; 
    part_POs [38] = global_term,     // pinName = y_res[12]; 
    part_POs [39] = global_term,     // pinName = y_res[13]; 
    part_POs [40] = global_term,     // pinName = y_res[14]; 
    part_POs [41] = global_term,     // pinName = y_res[15]; 
    part_POs [42] = global_term,     // pinName = y_res[16]; 
    part_POs [43] = global_term,     // pinName = y_res[17]; 
    part_POs [44] = global_term,     // pinName = y_res[18]; 
    part_POs [45] = global_term,     // pinName = y_res[19]; 
    part_POs [46] = global_term,     // pinName = y_res[1]; 
    part_POs [47] = global_term,     // pinName = y_res[20]; 
    part_POs [48] = global_term,     // pinName = y_res[21]; 
    part_POs [49] = global_term,     // pinName = y_res[22]; 
    part_POs [50] = global_term,     // pinName = y_res[23]; 
    part_POs [51] = global_term,     // pinName = y_res[24]; 
    part_POs [52] = global_term,     // pinName = y_res[25]; 
    part_POs [53] = global_term,     // pinName = y_res[26]; 
    part_POs [54] = global_term,     // pinName = y_res[27]; 
    part_POs [55] = global_term,     // pinName = y_res[28]; 
    part_POs [56] = global_term,     // pinName = y_res[29]; 
    part_POs [57] = global_term,     // pinName = y_res[2]; 
    part_POs [58] = global_term,     // pinName = y_res[30]; 
    part_POs [59] = global_term,     // pinName = y_res[31]; 
    part_POs [60] = global_term,     // pinName = y_res[3]; 
    part_POs [61] = global_term,     // pinName = y_res[4]; 
    part_POs [62] = global_term,     // pinName = y_res[5]; 
    part_POs [63] = global_term,     // pinName = y_res[6]; 
    part_POs [64] = global_term,     // pinName = y_res[7]; 
    part_POs [65] = global_term,     // pinName = y_res[8]; 
    part_POs [66] = global_term,     // pinName = y_res[9]; 
    part_POs [67] = global_term,     // pinName = z_res[0]; 
    part_POs [68] = global_term,     // pinName = z_res[10]; 
    part_POs [69] = global_term,     // pinName = z_res[11]; 
    part_POs [70] = global_term,     // pinName = z_res[12]; 
    part_POs [71] = global_term,     // pinName = z_res[13]; 
    part_POs [72] = global_term,     // pinName = z_res[14]; 
    part_POs [73] = global_term,     // pinName = z_res[15]; 
    part_POs [74] = global_term,     // pinName = z_res[16]; 
    part_POs [75] = global_term,     // pinName = z_res[17]; 
    part_POs [76] = global_term,     // pinName = z_res[18]; 
    part_POs [77] = global_term,     // pinName = z_res[19]; 
    part_POs [78] = global_term,     // pinName = z_res[1]; 
    part_POs [79] = global_term,     // pinName = z_res[20]; 
    part_POs [80] = global_term,     // pinName = z_res[21]; 
    part_POs [81] = global_term,     // pinName = z_res[22]; 
    part_POs [82] = global_term,     // pinName = z_res[23]; 
    part_POs [83] = global_term,     // pinName = z_res[24]; 
    part_POs [84] = global_term,     // pinName = z_res[25]; 
    part_POs [85] = global_term,     // pinName = z_res[26]; 
    part_POs [86] = global_term,     // pinName = z_res[27]; 
    part_POs [87] = global_term,     // pinName = z_res[28]; 
    part_POs [88] = global_term,     // pinName = z_res[29]; 
    part_POs [89] = global_term,     // pinName = z_res[2]; 
    part_POs [90] = global_term,     // pinName = z_res[30]; 
    part_POs [91] = global_term,     // pinName = z_res[31]; 
    part_POs [92] = global_term,     // pinName = z_res[3]; 
    part_POs [93] = global_term,     // pinName = z_res[4]; 
    part_POs [94] = global_term,     // pinName = z_res[5]; 
    part_POs [95] = global_term,     // pinName = z_res[6]; 
    part_POs [96] = global_term,     // pinName = z_res[7]; 
    part_POs [97] = global_term,     // pinName = z_res[8]; 
    part_POs [98] = global_term;      // pinName = z_res[9]; 

//***************************************************************************//
//                     OPEN THE FILE AND RUN SIMULATION                      //
//***************************************************************************//

  initial 
    begin 

      $timeformat ( -12, 2, " ps", 10 ); 

      `ifdef sdf_annotate 
        `ifdef SDF_Minimum 
          $sdf_annotate ("default.sdf",cordic_param_WIDTH32_ITERATIONS20_PIPELINE1_inst,,"sdf_Min.log","MINIMUM");
        `endif 
        `ifdef SDF_Maximum 
          $sdf_annotate ("default.sdf",cordic_param_WIDTH32_ITERATIONS20_PIPELINE1_inst,,"sdf_Max.log","MAXIMUM");
        `endif 
        `ifdef SDF_Typical
          $sdf_annotate ("default.sdf",cordic_param_WIDTH32_ITERATIONS20_PIPELINE1_inst,,"sdf_Typ.log","TYPICAL");
        `endif 
      `endif 

      `ifndef NOT_NC 
        if ( $test$plusargs ( "simvision" ) )  begin 
          $shm_open("simvision.shm"); 
          $shm_probe("AC"); 
        end  
      `endif 

      if ( $test$plusargs ( "vcd" ) )  begin 
        $dumpfile("out.vcd"); 
        $dumpvars(0,deliverables_FULLSCAN_cordic_param_WIDTH32_ITERATIONS20_PIPELINE1_scan ); 
      end  

      DATAFILE = 0; 
      sim_setup; 

      `ifdef MISCOMPAREDEBUG 
        diag_debug = 1'b0; 
        if ( $value$plusargs ( "MISCOMPAREDEBUGFILE=%s", DIAG_DEBUG_FILE )) begin 
          DIAG_DATAID = $fopen ( DIAG_DEBUG_FILE, "r" ); 
          if ( DIAG_DATAID ) begin 
            diag_debug = 1'b1; 
            $fclose ( DIAG_DATAID ); 
          end  
          else $display ( "\nERROR (TVE-951): Failed to open the file: Diagnostic 'MISCOMPAREDEBUGFILE' %0s. \n", DIAG_DEBUG_FILE ); 
        end  
      `endif  

      num_files = 0; 
      for ( TID = 1; TID <= 99; TID = TID + 1 ) begin 
        $sformat ( TESTFILE, "TESTFILE%0d=%s", TID, "%s" ); 
        if ( $value$plusargs ( TESTFILE, DATAFILE )) begin 
          DATAID = $fopen ( DATAFILE, "r" ); 
          if ( DATAID )  begin 
            sim_vector_file; 
            num_files = num_files + 1; 
          end  
          else $display ( "\nERROR (TVE-951): Failed to open the file: %0s. \n", DATAFILE ); 
        end  
      end  

      if ( FAILSETID )  $fclose ( FAILSETID ); 

      if ( DATAFILE )  begin
        $display ( "\nINFO (TVE-209): Cumulative Results: " ); 
        $display ( "                      Number of Files Simulated:        %0d ", num_files ); 
        $display ( "                      Total Number of Cycles:           %0d ", total_cycles ); 
        $display ( "                      Total Number of Tests:            %0d ", total_num_tests ); 
        $display ( "                        - Total Passed Tests:           %0d ", total_num_tests - total_num_failed_tests ); 
        $display ( "                        - Total Failed Tests:           %0d ", total_num_failed_tests ); 
        $display ( "                      Total Number of Compares:         %0.0f ", total_good_compares + total_miscompares ); 
        $display ( "                        - Total Good Compares:          %0.0f ", total_good_compares ); 
        $display ( "                        - Total Miscompares:            %0.0f \n", total_miscompares ); 
      end  
      else $display ( "\nWARNING (TVE-661): No input data files found. The data file must be specified using +TESTFILE1=<string>, +TESTFILE2=<string>, ... The +TESTFILEn=<string> keyword is an NC-Sim command. \n" ); 

      $finish; 

    end  

//***************************************************************************//
//                     DEFINE SIMULATION SETUP PROCEDURE                     //
//***************************************************************************//

  task sim_setup; 
    begin 

      total_good_compares = 0; 
      total_miscompares = 0; 
      miscompare_limit = 0; 
      total_num_tests = 0; 
      total_num_failed_tests = 0; 
      total_cycles = 0; 
      SOD = ""; 
      EOD = ""; 
      START = 0; 
      NUM_SHIFTS = 0; 
      MAX = 1; 

      sim_heart = 1'b0; 
      sim_range = 1'b1; 
      sim_range_measure = 1'b1; 
      sim_trace = 1'b0; 
      sim_debug = 1'b0; 
      sim_more_debug = 1'b0; 

      global_term = 1'bZ; 

      failset = 1'b0; 
      FAILSETID = 0; 

      CYCLE = 0; 
      SCANCYCLE = 0; 
      SERIALCYCLE = 0; 
      count_cycles = 1'b1; 
      SEQNUM = 0; 
      name_POs [1] = "finished";      // pinName = finished; 
      name_POs [2] = "scan_out";      // pinName = scan_out;  tf =  SO  ; 
      name_POs [3] = "x_res[0]";      // pinName = x_res[0]; 
      name_POs [4] = "x_res[10]";      // pinName = x_res[10]; 
      name_POs [5] = "x_res[11]";      // pinName = x_res[11]; 
      name_POs [6] = "x_res[12]";      // pinName = x_res[12]; 
      name_POs [7] = "x_res[13]";      // pinName = x_res[13]; 
      name_POs [8] = "x_res[14]";      // pinName = x_res[14]; 
      name_POs [9] = "x_res[15]";      // pinName = x_res[15]; 
      name_POs [10] = "x_res[16]";      // pinName = x_res[16]; 
      name_POs [11] = "x_res[17]";      // pinName = x_res[17]; 
      name_POs [12] = "x_res[18]";      // pinName = x_res[18]; 
      name_POs [13] = "x_res[19]";      // pinName = x_res[19]; 
      name_POs [14] = "x_res[1]";      // pinName = x_res[1]; 
      name_POs [15] = "x_res[20]";      // pinName = x_res[20]; 
      name_POs [16] = "x_res[21]";      // pinName = x_res[21]; 
      name_POs [17] = "x_res[22]";      // pinName = x_res[22]; 
      name_POs [18] = "x_res[23]";      // pinName = x_res[23]; 
      name_POs [19] = "x_res[24]";      // pinName = x_res[24]; 
      name_POs [20] = "x_res[25]";      // pinName = x_res[25]; 
      name_POs [21] = "x_res[26]";      // pinName = x_res[26]; 
      name_POs [22] = "x_res[27]";      // pinName = x_res[27]; 
      name_POs [23] = "x_res[28]";      // pinName = x_res[28]; 
      name_POs [24] = "x_res[29]";      // pinName = x_res[29]; 
      name_POs [25] = "x_res[2]";      // pinName = x_res[2]; 
      name_POs [26] = "x_res[30]";      // pinName = x_res[30]; 
      name_POs [27] = "x_res[31]";      // pinName = x_res[31]; 
      name_POs [28] = "x_res[3]";      // pinName = x_res[3]; 
      name_POs [29] = "x_res[4]";      // pinName = x_res[4]; 
      name_POs [30] = "x_res[5]";      // pinName = x_res[5]; 
      name_POs [31] = "x_res[6]";      // pinName = x_res[6]; 
      name_POs [32] = "x_res[7]";      // pinName = x_res[7]; 
      name_POs [33] = "x_res[8]";      // pinName = x_res[8]; 
      name_POs [34] = "x_res[9]";      // pinName = x_res[9]; 
      name_POs [35] = "y_res[0]";      // pinName = y_res[0]; 
      name_POs [36] = "y_res[10]";      // pinName = y_res[10]; 
      name_POs [37] = "y_res[11]";      // pinName = y_res[11]; 
      name_POs [38] = "y_res[12]";      // pinName = y_res[12]; 
      name_POs [39] = "y_res[13]";      // pinName = y_res[13]; 
      name_POs [40] = "y_res[14]";      // pinName = y_res[14]; 
      name_POs [41] = "y_res[15]";      // pinName = y_res[15]; 
      name_POs [42] = "y_res[16]";      // pinName = y_res[16]; 
      name_POs [43] = "y_res[17]";      // pinName = y_res[17]; 
      name_POs [44] = "y_res[18]";      // pinName = y_res[18]; 
      name_POs [45] = "y_res[19]";      // pinName = y_res[19]; 
      name_POs [46] = "y_res[1]";      // pinName = y_res[1]; 
      name_POs [47] = "y_res[20]";      // pinName = y_res[20]; 
      name_POs [48] = "y_res[21]";      // pinName = y_res[21]; 
      name_POs [49] = "y_res[22]";      // pinName = y_res[22]; 
      name_POs [50] = "y_res[23]";      // pinName = y_res[23]; 
      name_POs [51] = "y_res[24]";      // pinName = y_res[24]; 
      name_POs [52] = "y_res[25]";      // pinName = y_res[25]; 
      name_POs [53] = "y_res[26]";      // pinName = y_res[26]; 
      name_POs [54] = "y_res[27]";      // pinName = y_res[27]; 
      name_POs [55] = "y_res[28]";      // pinName = y_res[28]; 
      name_POs [56] = "y_res[29]";      // pinName = y_res[29]; 
      name_POs [57] = "y_res[2]";      // pinName = y_res[2]; 
      name_POs [58] = "y_res[30]";      // pinName = y_res[30]; 
      name_POs [59] = "y_res[31]";      // pinName = y_res[31]; 
      name_POs [60] = "y_res[3]";      // pinName = y_res[3]; 
      name_POs [61] = "y_res[4]";      // pinName = y_res[4]; 
      name_POs [62] = "y_res[5]";      // pinName = y_res[5]; 
      name_POs [63] = "y_res[6]";      // pinName = y_res[6]; 
      name_POs [64] = "y_res[7]";      // pinName = y_res[7]; 
      name_POs [65] = "y_res[8]";      // pinName = y_res[8]; 
      name_POs [66] = "y_res[9]";      // pinName = y_res[9]; 
      name_POs [67] = "z_res[0]";      // pinName = z_res[0]; 
      name_POs [68] = "z_res[10]";      // pinName = z_res[10]; 
      name_POs [69] = "z_res[11]";      // pinName = z_res[11]; 
      name_POs [70] = "z_res[12]";      // pinName = z_res[12]; 
      name_POs [71] = "z_res[13]";      // pinName = z_res[13]; 
      name_POs [72] = "z_res[14]";      // pinName = z_res[14]; 
      name_POs [73] = "z_res[15]";      // pinName = z_res[15]; 
      name_POs [74] = "z_res[16]";      // pinName = z_res[16]; 
      name_POs [75] = "z_res[17]";      // pinName = z_res[17]; 
      name_POs [76] = "z_res[18]";      // pinName = z_res[18]; 
      name_POs [77] = "z_res[19]";      // pinName = z_res[19]; 
      name_POs [78] = "z_res[1]";      // pinName = z_res[1]; 
      name_POs [79] = "z_res[20]";      // pinName = z_res[20]; 
      name_POs [80] = "z_res[21]";      // pinName = z_res[21]; 
      name_POs [81] = "z_res[22]";      // pinName = z_res[22]; 
      name_POs [82] = "z_res[23]";      // pinName = z_res[23]; 
      name_POs [83] = "z_res[24]";      // pinName = z_res[24]; 
      name_POs [84] = "z_res[25]";      // pinName = z_res[25]; 
      name_POs [85] = "z_res[26]";      // pinName = z_res[26]; 
      name_POs [86] = "z_res[27]";      // pinName = z_res[27]; 
      name_POs [87] = "z_res[28]";      // pinName = z_res[28]; 
      name_POs [88] = "z_res[29]";      // pinName = z_res[29]; 
      name_POs [89] = "z_res[2]";      // pinName = z_res[2]; 
      name_POs [90] = "z_res[30]";      // pinName = z_res[30]; 
      name_POs [91] = "z_res[31]";      // pinName = z_res[31]; 
      name_POs [92] = "z_res[3]";      // pinName = z_res[3]; 
      name_POs [93] = "z_res[4]";      // pinName = z_res[4]; 
      name_POs [94] = "z_res[5]";      // pinName = z_res[5]; 
      name_POs [95] = "z_res[6]";      // pinName = z_res[6]; 
      name_POs [96] = "z_res[7]";      // pinName = z_res[7]; 
      name_POs [97] = "z_res[8]";      // pinName = z_res[8]; 
      name_POs [98] = "z_res[9]";      // pinName = z_res[9]; 



      if ( $test$plusargs ( "MODUS_DEBUG" ) )  sim_trace = 1'b1; 

      if ( $test$plusargs ( "HEARTBEAT" ) )  sim_heart = 1'b1; 

      if ( $value$plusargs ( "START_RANGE=%s", SOD ) )  sim_range = 1'b0; 
      if ( $value$plusargs ( "START_RANGE=%s", SOD ) ) sim_range_measure = 1'b0;

      if ( $value$plusargs ( "END_RANGE=%s", EOD ) ); 

      if ( $value$plusargs ( "miscompare_limit=%0f", miscompare_limit ) ); 

      if ( $test$plusargs ( "FAILSET" ) )  failset = 1'b1; 

      stim_PIs = {102{1'bX}};   
      stim_CIs = 102'bX0XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX; 
      meas_POs = {98{1'bX}};   
      stim_CR_1 = {1959{1'b0}};   
      meas_OR_1 = {1959{1'bX}};   

    end  
  endtask  

//***************************************************************************//
//                          FAILSET SETUP PROCEDURE                          //
//***************************************************************************//

  task failset_setup; 
    begin 

      $sformat ( FAILSET, "%0s_FAILSET", DATAFILE ); 
      FAILSETID = $fopen ( FAILSET, "w" ); 
      if ( ! FAILSETID ) 
        $display ( "\nERROR (TVE-951): Failed to open the file: %0s. \n", FAILSET ); 

    end  
  endtask 

//***************************************************************************//
//                           SET UP FOR SIMULATION                           //
//***************************************************************************//

  task sim_vector_file; 
    begin 

      CYCLE = 0; 
      SCANCYCLE = 0; 
      SERIALCYCLE = 0; 
      good_compares = 0; 
      miscompares = 0; 
      measure_current = 0; 
      test_num = 0; 
      test_num_prev = 0; 
      failed_test_num = 0; 
      num_tests = 0; 
      num_failed_tests = 0; 
      scan_num = 0; 
      overlap = 0; 
      repeat_depth = 0; 
      repeat_heart = 1000; 


      $display ( "\nINFO (TVE-200): Simulating vector file: %0s ", DATAFILE ); 

      $display ( "\nINFO (TVE-189): Design:  cordic_param_WIDTH32_ITERATIONS20_PIPELINE1   Test Mode:  FULLSCAN   InExperiment:  cordic_param_WIDTH32_ITERATIONS20_PIPELINE1_scan " ); 
      start_of_current_line = $ftell ( DATAID ); 
      line_number = 1; 
      rc_read = $fscanf ( DATAID, "%d", CMD ); 
      while ( rc_read > 0 ) begin 

        cmd_code; 

        if ( rc_read > 0 )  begin 
          if ( sim_range )  begin 
            if (( miscompare_limit > 0 ) & ( miscompares > miscompare_limit ))  begin 
              sim_range = 1'b0; 
              if ( overlap )  num_tests = num_tests - 1; 
              $display ( "\nINFO (TVE-207): The miscompare limit (+miscompare_limit) of %0.0f has been reached. ", miscompare_limit ); 
            end  
            if ( EOD == pattern )  begin 
              sim_range = 1'b0; 
            end  
          end  
          start_of_current_line = $ftell ( DATAID ); 
          rc_read = $fscanf ( DATAID, "%d", CMD ); 
          if ( rc_read <= 0 )  begin 
            rc_read = $fgets ( COMMENT, DATAID ); 
            if ( rc_read > 0 )  bad_cmd_code; 
            else  line_number = 0; 
          end  
        end  
      end  

      if ( line_number == 0 )  begin
        $display ( "\nINFO (TVE-201): Simulation complete on vector file: %0s ", DATAFILE ); 
        $display ( "\nINFO (TVE-210): Results for vector file: %0s ", DATAFILE ); 
        $display ( "                      Number of Cycles:               %0d ", CYCLE ); 
        $display ( "                      Number of Tests:                %0d ", num_tests ); 
        $display ( "                        - Passed Tests:               %0d ", num_tests - num_failed_tests ); 
        $display ( "                        - Failed Tests:               %0d ", num_failed_tests ); 
        $display ( "                      Number of Compares:             %0.0f ", good_compares + miscompares ); 
        $display ( "                        - Good Compares:              %0.0f ", good_compares ); 
        $display ( "                        - Miscompares:                %0.0f ", miscompares ); 
        $display ( "                      Time:                       %t \n", $time ); 
      end  

      $fclose ( DATAID ); 

      total_good_compares = total_good_compares + good_compares; 

      total_miscompares = total_miscompares + miscompares; 

      total_num_tests = total_num_tests + num_tests; 

      total_num_failed_tests = total_num_failed_tests + num_failed_tests; 

      total_cycles = total_cycles + CYCLE; 

    end  
  endtask  

//***************************************************************************//
//                           DEFINE TEST PROCEDURE                           //
//***************************************************************************//

  task test_cycle; 
    begin 

      CYCLE = CYCLE + 1; 
      SERIALCYCLE = SERIALCYCLE + 1; 
     #0.000000;        // 0.000000 ns;  From the start of the cycle.
      part_PIs [1] = stim_PIs [1];      // pinName = SE;  tf = +SE  ; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [2] = stim_PIs [2];      // pinName = clk;  tf = -ES  ; testOffset = 0.000000;  scanOffset = 16.000000;  
      part_PIs [3] = stim_PIs [3];      // pinName = mode; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [4] = stim_PIs [4];      // pinName = reset;  tf = -SC  ; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [5] = stim_PIs [5];      // pinName = scan_in;  tf =  SI  ; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [6] = stim_PIs [6];      // pinName = start; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [7] = stim_PIs [7];      // pinName = x[0]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [8] = stim_PIs [8];      // pinName = x[10]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [9] = stim_PIs [9];      // pinName = x[11]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [10] = stim_PIs [10];      // pinName = x[12]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [11] = stim_PIs [11];      // pinName = x[13]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [12] = stim_PIs [12];      // pinName = x[14]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [13] = stim_PIs [13];      // pinName = x[15]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [14] = stim_PIs [14];      // pinName = x[16]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [15] = stim_PIs [15];      // pinName = x[17]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [16] = stim_PIs [16];      // pinName = x[18]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [17] = stim_PIs [17];      // pinName = x[19]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [18] = stim_PIs [18];      // pinName = x[1]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [19] = stim_PIs [19];      // pinName = x[20]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [20] = stim_PIs [20];      // pinName = x[21]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [21] = stim_PIs [21];      // pinName = x[22]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [22] = stim_PIs [22];      // pinName = x[23]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [23] = stim_PIs [23];      // pinName = x[24]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [24] = stim_PIs [24];      // pinName = x[25]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [25] = stim_PIs [25];      // pinName = x[26]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [26] = stim_PIs [26];      // pinName = x[27]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [27] = stim_PIs [27];      // pinName = x[28]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [28] = stim_PIs [28];      // pinName = x[29]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [29] = stim_PIs [29];      // pinName = x[2]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [30] = stim_PIs [30];      // pinName = x[30]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [31] = stim_PIs [31];      // pinName = x[31]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [32] = stim_PIs [32];      // pinName = x[3]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [33] = stim_PIs [33];      // pinName = x[4]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [34] = stim_PIs [34];      // pinName = x[5]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [35] = stim_PIs [35];      // pinName = x[6]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [36] = stim_PIs [36];      // pinName = x[7]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [37] = stim_PIs [37];      // pinName = x[8]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [38] = stim_PIs [38];      // pinName = x[9]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [39] = stim_PIs [39];      // pinName = y[0]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [40] = stim_PIs [40];      // pinName = y[10]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [41] = stim_PIs [41];      // pinName = y[11]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [42] = stim_PIs [42];      // pinName = y[12]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [43] = stim_PIs [43];      // pinName = y[13]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [44] = stim_PIs [44];      // pinName = y[14]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [45] = stim_PIs [45];      // pinName = y[15]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [46] = stim_PIs [46];      // pinName = y[16]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [47] = stim_PIs [47];      // pinName = y[17]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [48] = stim_PIs [48];      // pinName = y[18]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [49] = stim_PIs [49];      // pinName = y[19]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [50] = stim_PIs [50];      // pinName = y[1]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [51] = stim_PIs [51];      // pinName = y[20]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [52] = stim_PIs [52];      // pinName = y[21]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [53] = stim_PIs [53];      // pinName = y[22]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [54] = stim_PIs [54];      // pinName = y[23]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [55] = stim_PIs [55];      // pinName = y[24]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [56] = stim_PIs [56];      // pinName = y[25]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [57] = stim_PIs [57];      // pinName = y[26]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [58] = stim_PIs [58];      // pinName = y[27]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [59] = stim_PIs [59];      // pinName = y[28]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [60] = stim_PIs [60];      // pinName = y[29]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [61] = stim_PIs [61];      // pinName = y[2]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [62] = stim_PIs [62];      // pinName = y[30]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [63] = stim_PIs [63];      // pinName = y[31]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [64] = stim_PIs [64];      // pinName = y[3]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [65] = stim_PIs [65];      // pinName = y[4]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [66] = stim_PIs [66];      // pinName = y[5]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [67] = stim_PIs [67];      // pinName = y[6]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [68] = stim_PIs [68];      // pinName = y[7]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [69] = stim_PIs [69];      // pinName = y[8]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [70] = stim_PIs [70];      // pinName = y[9]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [71] = stim_PIs [71];      // pinName = z[0]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [72] = stim_PIs [72];      // pinName = z[10]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [73] = stim_PIs [73];      // pinName = z[11]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [74] = stim_PIs [74];      // pinName = z[12]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [75] = stim_PIs [75];      // pinName = z[13]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [76] = stim_PIs [76];      // pinName = z[14]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [77] = stim_PIs [77];      // pinName = z[15]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [78] = stim_PIs [78];      // pinName = z[16]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [79] = stim_PIs [79];      // pinName = z[17]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [80] = stim_PIs [80];      // pinName = z[18]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [81] = stim_PIs [81];      // pinName = z[19]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [82] = stim_PIs [82];      // pinName = z[1]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [83] = stim_PIs [83];      // pinName = z[20]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [84] = stim_PIs [84];      // pinName = z[21]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [85] = stim_PIs [85];      // pinName = z[22]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [86] = stim_PIs [86];      // pinName = z[23]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [87] = stim_PIs [87];      // pinName = z[24]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [88] = stim_PIs [88];      // pinName = z[25]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [89] = stim_PIs [89];      // pinName = z[26]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [90] = stim_PIs [90];      // pinName = z[27]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [91] = stim_PIs [91];      // pinName = z[28]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [92] = stim_PIs [92];      // pinName = z[29]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [93] = stim_PIs [93];      // pinName = z[2]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [94] = stim_PIs [94];      // pinName = z[30]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [95] = stim_PIs [95];      // pinName = z[31]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [96] = stim_PIs [96];      // pinName = z[3]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [97] = stim_PIs [97];      // pinName = z[4]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [98] = stim_PIs [98];      // pinName = z[5]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [99] = stim_PIs [99];      // pinName = z[6]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [100] = stim_PIs [100];      // pinName = z[7]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [101] = stim_PIs [101];      // pinName = z[8]; testOffset = 0.000000;  scanOffset = 0.000000;  
      part_PIs [102] = stim_PIs [102];      // pinName = z[9]; testOffset = 0.000000;  scanOffset = 0.000000;  
     #72.000000;        // 72.000000 ns;  From the start of the cycle.

      for ( POnum = 1; POnum <= 98; POnum = POnum + 1 ) begin 
        if (( part_POs [ POnum ] !== meas_POs [ POnum ] ) & ( meas_POs [ POnum ] !== 1'bX )) begin 
          if ( test_num != failed_test_num )  begin 
            num_failed_tests = num_failed_tests + 1; 
            failed_test_num = test_num; 
          end  
          miscompares = miscompares + 1; 
          $display ( "\nWARNING (TVE-650): PO miscompare at Test: %0d  Odometer: %0s  Relative Cycle: %0d  Time: %0t ", test_num, PATTERN, CYCLE, $time ); 
          $display ( "           Expected: %0b   Simulated: %0b   On PO: %0s   ", meas_POs [ POnum ], part_POs [ POnum ], name_POs [ POnum ] ); 

          if (( failset ) & ( FAILSETID == 0 ))  failset_setup; 
          if ( FAILSETID ) begin 
            $fdisplay ( FAILSETID, " Chip %0s pad %0s pattern %0s position %0d value %0b ", "cordic_param_WIDTH32_ITERATIONS20_PIPELINE1", name_POs [ POnum ], PATTERN, -1, part_POs [ POnum ] ); 
          end  
        end  
        else if ( meas_POs [ POnum ] !== 1'bX )  good_compares = good_compares + 1; 
      end  
     #8.000000;        // 80.000000 ns;  From the start of the cycle.
      meas_POs = {98{1'bX}}; 

    end  
  endtask  

//***************************************************************************//
//                       DEFINE SCAN PRECOND PROCEDURE                       //
//***************************************************************************//

  task Scan_Preconditioning_Sequence_TM_1_SEQ_1_SOP_1; 
    begin 

      PROCESSNAME = "SCAN PRECONDITIONING (Scan_Preconditioning_Sequence)";
      stim_PIs [1] = 1'b1;      // pinName = SE;  tf = +SE  ; testOffset = 0.000000;  scanOffset = 0.000000;  

      test_cycle; 
      PROCESSNAME = "";
      PROCESSNAME = "";

    end  
  endtask  

//***************************************************************************//
//                      DEFINE SCAN SEQUENCE PROCEDURE                       //
//***************************************************************************//

  task Scan_Sequence_TM_1_SEQ_2_SOP_1; 
    begin 

      PROCESSNAME = "SCAN SEQUENCE (Scan_Sequence)";
      if (sim_range ) sim_range_measure = 1'b1 ;
      if ( overlap )  test_num = test_num - 1; 
      START = 0; 
      for ( SCANCYCLE = 1; SCANCYCLE <= MAX; SCANCYCLE = SCANCYCLE + 1 ) begin 
        CYCLE = CYCLE + 1; 
        SERIALCYCLE = SERIALCYCLE + 1; 
     #0.000000;        // 0.000000 ns;  From the start of the cycle.
        part_PIs [5] = stim_CR_1 [ 0 + SCANCYCLE ];      // pinName = scan_in;  tf =  SI  ; testOffset = 0.000000;  scanOffset = 0.000000;  
     #8.000000;        // 8.000000 ns;  From the start of the cycle.

        if (( part_POs [2] !== meas_OR_1 [ 0 + SCANCYCLE ] ) & ( meas_OR_1 [ 0 + SCANCYCLE ] !== 1'bX )) begin      // pinName = scan_out;  tf =  SO  ; 
          if ( test_num != failed_test_num )  begin 
            num_failed_tests = num_failed_tests + 1; 
            failed_test_num = test_num; 
          end  
          miscompares = miscompares + 1; 
          $display ( "\nWARNING (TVE-660): Serial scan miscompare at Test: %0d  Odometer: %0s  Relative Cycle: %0d  Time: %0t ", test_num, PATTERN, CYCLE, $time ); 
          $display ( "           Expected: %0b   Simulated: %0b   Observe Register (OR) = 1;   Measured on Scan Cycle: %0d   Measured at SO: %0s   ", meas_OR_1 [ 0 + SCANCYCLE ], part_POs [2], SCANCYCLE, name_POs [2] ); 

          if (( failset ) & ( FAILSETID == 0 ))  failset_setup; 
          if ( FAILSETID ) begin 
            $fdisplay ( FAILSETID, " Chip %0s pad %0s pattern %0s position %0d value %0b ", "cordic_param_WIDTH32_ITERATIONS20_PIPELINE1", name_POs [2], PATTERN, SCANCYCLE, part_POs [2] ); 
          end  
        end  
        else  begin 
          if ( meas_OR_1 [ 0 + SCANCYCLE ] !== 1'bX )  begin 
            good_compares = good_compares + 1;
          end 
        end 
     #8.000000;        // 16.000000 ns;  From the start of the cycle.
        part_PIs [2] = 1'b1;      // pinName = clk;  tf = -ES  ; testOffset = 0.000000;  scanOffset = 16.000000;  
     #8.000000;        // 24.000000 ns;  From the start of the cycle.
        part_PIs [2] = 1'b0;      // pinName = clk;  tf = -ES  ; testOffset = 0.000000;  scanOffset = 16.000000;  
     #56.000000;        // 80.000000 ns;  From the start of the cycle.
      end  
      meas_OR_1 = {1959{1'bX}};   
      stim_CR_1 = {1959{1'b0}};   
      stim_PIs = part_PIs; 
      SCANCYCLE = 0; 
      NUM_SHIFTS = 0; 
      if ( overlap )  test_num = test_num + 1; 
      PROCESSNAME = "";

    end  
  endtask  

//***************************************************************************//
//                 READ COMMANDS AND DATA AND RUN SIMULATION                 //
//***************************************************************************//

  task cmd_code; 
    begin 

      if ( sim_trace )  $display ( "\nCommand code:  %0d ", CMD ); 

      case ( CMD ) 

        000: begin 
          rc_read = 0;  // This will stop execution 
          line_number = line_number + 1; 
        end  

        100: begin 
          rc_read = $fgets ( COMMENT, DATAID ); 
          if ( rc_read > 0 )  begin 
          end  
          else  begin 
            $display ( "\nERROR (TVE-998): Unrecognizable data at line %0.0f in file: %0s \n", line_number, DATAFILE ); 
            $display ( "  Command code = %0d, Unrecognized data = %0s \n", CMD, COMMENT ); 
          end  
          line_number = line_number + 1; 
        end  

        104: begin 
          rc_read = $fgets ( PROCESSNAME, DATAID ); 
          if ( rc_read > 0 )  begin 
            if ( $value$plusargs ( "START_RANGE=%s", SOD ) ) begin
              if( sim_range == 1'b0 && PROCESSNAME == 4096'b100000010011010100111101000100010001010100100101001110010010010101010000001010) begin // PROCESSNAME == MODEINIT in ASCII
                sim_range = 1'b1 ;
              end
              if( sim_range==1'b1 && PROCESSNAME == 4096'b1000000010000000001010) begin // PROCESSNAME == '' in ASCII 
                sim_range = 1'b0 ;
              end
            end
          end  
          else  begin 
            $display ( "\nERROR (TVE-998): Unrecognizable data at line %0.0f in file: %0s \n", line_number, DATAFILE ); 
            $display ( "  Command code = %0d, Unrecognized data = %0s \n", CMD, PROCESSNAME ); 
          end  
          line_number = line_number + 1; 
        end  

        110: begin 
          rc_read = $fgets ( COMMENT, DATAID ); 
          if ( rc_read > 0 )  begin 
            $display ( "\n %0s ", COMMENT ); 
          end  
          else  begin 
            $display ( "\nERROR (TVE-998): Unrecognizable data at line %0.0f in file: %0s \n", line_number, DATAFILE ); 
            $display ( "  Command code = %0d, Unrecognized data = %0s \n", CMD, COMMENT ); 
          end  
          line_number = line_number + 1; 
        end  

        151: begin 
          test_num_prev = test_num; 
          rc_read = $fscanf ( DATAID, "%d", test_num ); 
          if ( rc_read > 0 )  begin 
            if (( test_num != test_num_prev ) && ( test_num != 0 ) && ( sim_range ))  num_tests = num_tests + 1; 
          end  
          else  bad_cmd_code; 

          rc_read = $fscanf ( DATAID, "%d", scan_num ); 
          if ( rc_read > 0 )  begin 
          end  
          else  bad_cmd_code; 

          rc_read = $fscanf ( DATAID, "%d", overlap ); 
          if ( rc_read > 0 )  begin 
          end  
          else  bad_cmd_code; 

          line_number = line_number + 1; 
        end  

        200: begin 
          if ( rc_read > 0 )  begin 
            rc_read = $fscanf ( DATAID, "%b", stim_PIs [1:102] ); 
            if ( rc_read <= 0 )  bad_cmd_code; 
            line_number = line_number + 1; 
          end  
        end  

        201: begin 
          if ( rc_read > 0 )  begin 
            rc_read = $fscanf ( DATAID, "%b", stim_CIs [1:102] ); 
            if ( rc_read <= 0 )  bad_cmd_code; 
            line_number = line_number + 1; 
          end  
        end  

        202: begin 
          if ( rc_read > 0 )  begin 
            rc_read = $fscanf ( DATAID, "%b", meas_POs [1:98] ); 
            if (sim_range_measure == 1'b0 ) meas_POs = 'bx;
            if ( rc_read <= 0 )  bad_cmd_code; 
            line_number = line_number + 1; 
          end  
        end  

        203: begin 
          rc_read = $fscanf ( DATAID, "%b", global_term ); 
          if ( rc_read > 0 )  begin 
          end  
          else  bad_cmd_code; 
          line_number = line_number + 1; 
        end  

        300: begin 
          rc_read = $fscanf ( DATAID, "%d", MODENUM ); 
          if ( rc_read <= 0 )  bad_cmd_code; 
          else  begin 

            case ( MODENUM ) 

              1: begin 
                rc_read = $fscanf ( DATAID, "%d", SCANNUM ); 
                if ( rc_read <= 0 )  bad_cmd_code; 
                else  begin 

                  case ( SCANNUM ) 

                    1: begin 

                      if ( rc_read > 0 )  begin 
                        rc_read = $fscanf ( DATAID, "%b", stim_CR_1 [1:1000] ); 
                        if ( rc_read <= 0 )  bad_cmd_code; 
                        line_number = line_number + 1; 
                      end  

                      if ( rc_read > 0 )  begin 
                        rc_read = $fscanf ( DATAID, "%b", stim_CR_1 [1001:1959] ); 
                        if ( rc_read <= 0 )  bad_cmd_code; 
                        line_number = line_number + 1; 
                      end  
                    end  

                  endcase  
                end  
              end  

            endcase  
          end  
        end  

        301: begin 
          rc_read = $fscanf ( DATAID, "%d", MODENUM ); 
          if ( rc_read <= 0 )  bad_cmd_code; 
          else  begin 

            case ( MODENUM ) 

              1: begin 
                rc_read = $fscanf ( DATAID, "%d", SCANNUM ); 
                if ( rc_read <= 0 )  bad_cmd_code; 
                else  begin 

                  case ( SCANNUM ) 

                    1: begin 

                      if ( rc_read > 0 )  begin 
                        rc_read = $fscanf ( DATAID, "%b", meas_OR_1 [1:1000] ); 
                        if (sim_range_measure == 1'b0 ) meas_OR_1 = 'bx;
                        if ( rc_read <= 0 )  bad_cmd_code; 
                        line_number = line_number + 1; 
                      end  

                      if ( rc_read > 0 )  begin 
                        rc_read = $fscanf ( DATAID, "%b", meas_OR_1 [1001:1959] ); 
                        if (sim_range_measure == 1'b0 ) meas_OR_1 = 'bx;
                        if ( rc_read <= 0 )  bad_cmd_code; 
                        line_number = line_number + 1; 
                      end  
                    end  

                  endcase  
                end  
              end  

            endcase  
          end  
        end  

        400: begin 
          if ( sim_range )  test_cycle; 
          line_number = line_number + 1; 
        end  

        500: begin 
          repeat_depth = repeat_depth + 1; 
          rc_read = $fscanf ( DATAID, "%d", num_repeats [repeat_depth] ); 
          if ( rc_read > 0 )  begin 
            start_of_repeat[repeat_depth] = $ftell ( DATAID ); 
          end  
          else  bad_cmd_code; 
          if ((sim_range & sim_heart) && repeat_heart) 
            $display ( "\nINFO (TVE-202): Simulating Test: %0d  Odometer: %0s  Relative Cycle: %0d  Time: %0t  Tests Passed %0d of %0d, Failed %0d.  Start of %0d cycles of a repeat loop.", test_num, pattern, CYCLE + 1, $time, num_tests - num_failed_tests, num_tests, num_failed_tests, num_repeats [repeat_depth] ); 
          line_number = line_number + 1; 
        end  

        501: begin 
          num_repeats [repeat_depth] = num_repeats [repeat_depth] - 1; 
          if ( num_repeats [repeat_depth] )  begin 
            if ((sim_range & sim_heart) && repeat_heart && (num_repeats [repeat_depth] % repeat_heart == 0 )) 
              $display ( "\nINFO (TVE-202): Simulating Test: %0d  Odometer: %0s  Relative Cycle: %0d  Time: %0t  Tests Passed %0d of %0d, Failed %0d.  Number of cycles remaining in this repeat loop is %0d.", test_num, pattern, CYCLE + 1, $time, num_tests - num_failed_tests, num_tests, num_failed_tests, num_repeats [repeat_depth] ); 
            rc_read = $fseek ( DATAID, start_of_repeat [repeat_depth], 0 ); 
            rc_read = 1; 
            fseek_offset = $ftell ( DATAID ); 
            if ( fseek_offset != start_of_repeat [repeat_depth] )  begin 
              $display ( "\nERROR (TVE-956): A Verilog simulator limitation in the fseek routine has been reached.  The size of the Verilog Data file is so big that it can not support branching using fseek in the Verilog simulator.  Any branching after 9,223,372,036,854,775,807 (0x7fffffffffffffff) bytes of data will not run correctly under the Verilog simulator.  It is recommended that you break up the Verilog Data file using the keyword maxvectorsperfile.  The Verilog Data file:  %0s  \n", DATAFILE ); 
              rc_read = 0;  // This will stop execution 
            end  
          end  
          else  repeat_depth = repeat_depth - 1; 
          line_number = line_number + 1; 
        end  

        600: begin 
          rc_read = $fscanf ( DATAID, "%d", MODENUM ); 
          if ( rc_read <= 0 )  bad_cmd_code; 
          else  begin 

            case ( MODENUM ) 

              1: begin 
                rc_read = $fscanf ( DATAID, "%d", SEQNUM ); 
                if ( rc_read <= 0 )  bad_cmd_code; 
                else  begin 

                  case ( SEQNUM ) 

                    1: begin 
                      rc_read = $fscanf ( DATAID, "%d", MAX ); 
                      if ( rc_read > 0 )  begin 
                        if ( sim_range )  Scan_Preconditioning_Sequence_TM_1_SEQ_1_SOP_1; 
                      end  
                      else  bad_cmd_code; 
                      line_number = line_number + 1; 
                    end  

                    2: begin 
                      rc_read = $fscanf ( DATAID, "%d", MAX ); 
                      if ( rc_read > 0 )  begin 
                        if ( sim_range )  Scan_Sequence_TM_1_SEQ_2_SOP_1; 
                      end  
                      else  bad_cmd_code; 
                      line_number = line_number + 1; 
                    end  

                  endcase  
                end  
              end 

            endcase  
          end  
        end  

        900: begin 
          rc_read = $fscanf ( DATAID, "%s", pattern ); 
          if ( rc_read > 0 )  begin 
            if ( SOD == pattern )  begin 
              sim_range = 1'b1; 
            end  
            if (( sim_range ) & ( scan_num > 0 ))  begin 
              if ( sim_heart > 0 )  begin 
                if ( overlap )  $display ( "\nINFO (TVE-211): Simulating Test: %0d  Odometer: %0s  Relative Cycle: %0d  Time: %0t  Relative Scan: %0d  Overlap Tests %0d and %0d.  Tests Passed %0d of %0d, Failed %0d. ", test_num - 1, pattern, CYCLE + 1, $time, scan_num, test_num - 1, test_num, num_tests - num_failed_tests - 1, num_tests - 1, num_failed_tests ); 
                else  $display ( "\nINFO (TVE-211): Simulating Test: %0d  Odometer: %0s  Relative Cycle: %0d  Time: %0t  Relative Scan: %0d  Tests Passed %0d of %0d, Failed %0d. ", test_num, pattern, CYCLE + 1, $time, scan_num, num_tests - num_failed_tests, num_tests, num_failed_tests ); 
              end  
              scan_num = 0; 
            end  
            else if ( sim_range & sim_heart )  begin 
              $display ( "\nINFO (TVE-202): Simulating Test: %0d  Odometer: %0s  Relative Cycle: %0d  Time: %0t  Tests Passed %0d of %0d, Failed %0d. ", test_num, pattern, CYCLE + 1, $time, num_tests - num_failed_tests, num_tests, num_failed_tests ); 
            end  
          end  
          else  bad_cmd_code; 
          line_number = line_number + 1; 
        end  

        901: begin 
          rc_read = $fscanf ( DATAID, "%s", PATTERN ); 
          if ( rc_read > 0 )  begin 
          end  
          else  bad_cmd_code; 
          line_number = line_number + 1; 
        end  

        903: begin 
          measure_current = measure_current + 1; 
          line_number = line_number + 1; 
        end  

        904: begin 
          rc_read = $fscanf ( DATAID, "%s", eventID ); 
          if ( rc_read > 0 )  begin 
            `ifdef MISCOMPAREDEBUG 
              if ( diag_debug ) begin 
                $processSimulationDebugFile ( DIAG_DEBUG_FILE, "cordic_param_WIDTH32_ITERATIONS20_PIPELINE1_inst", eventID ); 
              end 
            `endif 
          end  
          else  bad_cmd_code; 
          line_number = line_number + 1; 
        end  

        905: begin 
          rc_read = $fscanf ( DATAID, "%s", eventID ); 
          if ( rc_read > 0 )  begin 
            `ifdef MISCOMPAREDEBUG 
              if ( diag_debug ) begin 
                $processSimulationDebugFile ( DIAG_DEBUG_FILE, "cordic_param_WIDTH32_ITERATIONS20_PIPELINE1_inst", eventID ); 
              end 
            `endif 
          end  
          else  bad_cmd_code; 
          line_number = line_number + 1; 
        end  


        default: begin 
          bad_cmd_code; 
          rc_read = 0;  // This will stop execution 
          line_number = line_number + 1; 
        end  

      endcase  

    end  
  endtask  

//***************************************************************************//
//                          PRINT BAD CMD CODE DATA                          //
//***************************************************************************//

  task bad_cmd_code; 
    begin 

      $display ( "\nERROR (TVE-998): Unrecognizable data at line %0.0f in file: %0s \n", line_number, DATAFILE ); 
      start_of_current_line = $ftell ( DATAID ); 
      rc_read = $fgets ( COMMENT, DATAID ); 
      $display ( "  Command code = %0d, Unrecognized data = %0s \n", CMD, COMMENT ); 
      rc_read = 0;  // This will stop execution 

    end  
  endtask  

  endmodule 
