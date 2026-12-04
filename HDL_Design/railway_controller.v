module railway_controller #(
    parameter CLK_FREQ = 50_000_000,
    parameter WARNING_SECONDS = 3,
    parameter GATE_TIMEOUT_SECONDS = 5
)(
    input wire clk,
    input wire reset,
    input wire sensor1,
    input wire sensor2,
    input wire gate_closed,
    input wire gate_opened,
    input wire recovery,

    output reg gate_control,
    output reg red_light,
    output reg green_light,
    output reg buzzer
);

    // Timing parameters
    localparam WARNING_COUNT =
        CLK_FREQ * WARNING_SECONDS;

    localparam GATE_TIMEOUT_COUNT =
        CLK_FREQ * GATE_TIMEOUT_SECONDS;

    // FSM state definitions
    localparam IDLE          = 3'b000;
    localparam WARNING       = 3'b001;
    localparam CLOSING       = 3'b010;
    localparam TRAIN_PASSING = 3'b011;
    localparam OPENING       = 3'b100;
    localparam SAFE_STOP     = 3'b101;

    reg [2:0] current_state;
    reg [2:0] next_state;

    reg [31:0] timer;
    reg exit_detected;
    reg exit_cleared;

    // Synchronization registers
    reg s1_meta, s1_sync;
    reg s2_meta, s2_sync;
    reg gc_meta, gc_sync;
    reg go_meta, go_sync;
    reg rec_meta, rec_sync;

    // Synchronize external inputs
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            s1_meta  <= 0;
            s1_sync  <= 0;
            s2_meta  <= 0;
            s2_sync  <= 0;
            gc_meta  <= 0;
            gc_sync  <= 0;
            go_meta  <= 0;
            go_sync  <= 0;
            rec_meta <= 0;
            rec_sync <= 0;
        end
        else begin
            s1_meta  <= sensor1;
            s1_sync  <= s1_meta;

            s2_meta  <= sensor2;
            s2_sync  <= s2_meta;

            gc_meta  <= gate_closed;
            gc_sync  <= gc_meta;

            go_meta  <= gate_opened;
            go_sync  <= go_meta;

            rec_meta <= recovery;
            rec_sync <= rec_meta;
        end
    end

    // State register
    always @(posedge clk or posedge reset) begin
        if (reset)
            current_state <= SAFE_STOP;
        else
            current_state <= next_state;
    end

    // Timer logic
    always @(posedge clk or posedge reset) begin
        if (reset)
            timer <= 0;
        else if (current_state != next_state)
            timer <= 0;
        else if (current_state == WARNING ||
                 current_state == CLOSING ||
                 current_state == OPENING) begin
            if (timer != 32'hFFFFFFFF)
                timer <= timer + 1;
        end
        else
            timer <= 0;
    end

    // Train exit detection
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            exit_detected <= 0;
            exit_cleared  <= 0;
        end
        else if (current_state == IDLE ||
                 current_state == SAFE_STOP ||
                 current_state == OPENING) begin
            exit_detected <= 0;
            exit_cleared  <= 0;
        end
        else begin
            if (s2_sync)
                exit_detected <= 1;

            if (exit_detected && !s2_sync)
                exit_cleared <= 1;
        end
    end

    // Next-state logic
    always @(*) begin

        next_state = current_state;

        // Contradictory gate-position feedback
        if (gc_sync && go_sync)
            next_state = SAFE_STOP;

        else begin
            case (current_state)

                IDLE: begin
                    if (!go_sync || s2_sync)
                        next_state = SAFE_STOP;
                    else if (s1_sync)
                        next_state = WARNING;
                end

                WARNING: begin
                    if (!go_sync)
                        next_state = SAFE_STOP;
                    else if (timer >= WARNING_COUNT - 1)
                        next_state = CLOSING;
                end

                CLOSING: begin
                    if (gc_sync)
                        next_state = TRAIN_PASSING;
                    else if (timer >= GATE_TIMEOUT_COUNT - 1)
                        next_state = SAFE_STOP;
                end

                TRAIN_PASSING: begin
                    if (!gc_sync)
                        next_state = SAFE_STOP;
                    else if (exit_cleared &&
                             !s1_sync && !s2_sync)
                        next_state = OPENING;
                end

                OPENING: begin
                    if (s1_sync || s2_sync)
                        next_state = CLOSING;
                    else if (go_sync)
                        next_state = IDLE;
                    else if (timer >= GATE_TIMEOUT_COUNT - 1)
                        next_state = SAFE_STOP;
                end

                SAFE_STOP: begin
                    if (rec_sync && gc_sync &&
                        !s1_sync && !s2_sync)
                        next_state = OPENING;
                end

                default: begin
                    next_state = SAFE_STOP;
                end

            endcase
        end
    end

    // Moore FSM output logic
    always @(*) begin

        // Default safe outputs
        gate_control = 1'b1;
        red_light    = 1'b1;
        green_light  = 1'b0;
        buzzer       = 1'b1;

        case (current_state)

            IDLE: begin
                gate_control = 0;
                red_light    = 0;
                green_light  = 1;
                buzzer       = 0;
            end

            WARNING: begin
                gate_control = 0;
                red_light    = 1;
                green_light  = 0;
                buzzer       = 1;
            end

            CLOSING: begin
                gate_control = 1;
                red_light    = 1;
                green_light  = 0;
                buzzer       = 1;
            end

            TRAIN_PASSING: begin
                gate_control = 1;
                red_light    = 1;
                green_light  = 0;
                buzzer       = 1;
            end

            OPENING: begin
                gate_control = 0;
                red_light    = 1;
                green_light  = 0;
                buzzer       = 0;
            end

            SAFE_STOP: begin
                gate_control = 1;
                red_light    = 1;
                green_light  = 0;
                buzzer       = 1;
            end

        endcase
    end

endmodule