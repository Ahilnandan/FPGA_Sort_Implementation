module uart_tx#(parameter CLKS_PER_BIT = 115200)(
        input i_clk,
        input i_tx_dv, //transmit data valid
        input [7:0]i_tx_byte, //8-bit byte that is supposed to be sent is stored in here
        
        output o_tx_active, //high when transmitting 
        output reg o_tx_serial, // serial data pin (to pc)
        output o_tx_done //a 1-clk pulse when transmission is complete         
    );
    
    //FSM
    localparam S_IDLE = 3'b000; //waiting to start signal
    localparam S_TX_START_BIT = 3'b001; //sending the start bit(low)
    localparam S_TX_DATA_BITS = 3'b010; //sending the 8 bits data
    localparam S_TX_STOP_BIT = 3'b011; //sending the stop bit 
    localparam S_CLEANUP = 3'b100; //pulsing o_tx_done
    
    reg[2:0] r_SM_Main = S_IDLE; //holds the currect FSM
    reg[15:0] r_Clock_Count = 0; 
    reg[2:0] r_Bit_Index = 0; //bits are stored here
    
    reg[7:0] r_Tx_Data = 0;
    reg r_Tx_Done = 0;
    reg r_Tx_Active = 0;
    
    always@(posedge i_clk)begin
        case(r_SM_Main)
            S_IDLE: begin
                o_tx_serial <= 1'b1; //Drive line High (UART idle state)
                r_Tx_Done <= 1'b0;
                r_Clock_Count <= 0;
                r_Bit_Index <= 0;
                
                if(i_tx_dv == 1'b1)begin
                    //go
                    r_Tx_Active <= 1'b1; //set Busy signal
                    r_Tx_Data <= i_tx_byte; //Latch the data to be sent
                    r_SM_Main <= S_TX_START_BIT;
                end else begin
                    r_Tx_Active <= 1'b0; //Not busy
                end
            end
           
           //2. START BIT STATE: Send the Start Bit (low)
            S_TX_START_BIT : begin
                o_tx_serial <= 1'b0; //Drive line low
                
               //now wait for one full bit time
                if(r_Clock_Count < CLKS_PER_BIT - 1)begin
                    r_Clock_Count <= r_Clock_Count + 1;
                end else begin
                    r_Clock_Count <= 0;
                    r_SM_Main <= S_TX_DATA_BITS; //Move to data
                end
            end
            
            //3. Data bits : send all 8 bits, lsb first
            S_TX_DATA_BITS : begin
                o_tx_serial <= r_Tx_Data[r_Bit_Index]; //send the current bit
                
                //wait for one full bit time
                if(r_Clock_Count < CLKS_PER_BIT - 1)begin
                    r_Clock_Count <= r_Clock_Count + 1;
                end else begin
                    r_Clock_Count <= 0;
                    
                    //check if we have semt all 8 bits
                    if(r_Bit_Index < 7)begin
                        r_Bit_Index <= r_Bit_Index + 1; //moving on next bit
                        r_SM_Main <= S_TX_DATA_BITS; //Stay in this state
                    end else begin
                        r_Bit_Index <= 0; //al bits sent, reset bit index
                        r_SM_Main <= S_TX_STOP_BIT; //move to stop bit
                    end
                end
            end
            
            //4. STOP BIT State : Send the stop bit(high)
            S_TX_STOP_BIT : begin
                o_tx_serial <= 1'b1; //Drive line high
                
                //wait for one full bit time
                if(r_Clock_Count < CLKS_PER_BIT - 1)begin
                    r_Clock_Count <= r_Clock_Count + 1;
                end else begin
                    r_Tx_Done <= 1'b1; //pulse done signal
                    r_Clock_Count <= 0;
                    r_SM_Main <= S_CLEANUP;
                    r_Tx_Active <= 1'b0; //no longer busy 
                end
            end
            
            //5. CLEANUP State : lasts one clock cycle
            S_CLEANUP : begin
                r_Tx_Done <= 1'b0; //De-assert Done(so its just a pulse)
                r_SM_Main <= S_IDLE;
            end
            
            default : r_SM_Main <= S_IDLE;
        endcase
      end
      
      assign o_tx_active = r_Tx_Active;
      assign o_tx_done = r_Tx_Done;
endmodule
