// Gowin derives the CLKDIV pixel clock from rPLL. Keep both constrained.
// Only the first synchronizer D pins are asynchronous. Every toggle is
// held until acknowledged. Underflow is sticky until a common reset.
set_false_path -through [get_pins {u_loader/u_board/u_system/u_video/first_sync_q_0_s0/D}]
set_false_path -through [get_pins {u_loader/u_board/u_system/u_video/step_sync_q_0_s0/D}]
set_false_path -through [get_pins {u_loader/u_board/u_system/u_video/done_sync_q_0_s0/D}]
set_false_path -through [get_pins {u_loader/u_board/u_system/underflow_sync_q_0_s0/D}]
