import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

void main(List<String> args) {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Tic Tac Toe",
      home: GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  List board = List.filled(9, 0); // [0,0,0,0,0,0,0,0,0,]
  int player = 1;
  int computer = 3;
  int playerCoin = 0;
  int playerWinning = 0;
  int computerWinning = 0;
  String status = '';
  int time = 60;
  Timer? _timer;

  @override
  initState() {
    super.initState();
    countDown();
  }

  countDown() async {
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (time > 0) {
        setState(() {
          time--;
        });
      } else {
        _timer?.cancel();
        timer.cancel();
      }
    });
  }

  Future runComputer() async {
    await Future.delayed(Duration(milliseconds: 300), () {
      if (isWin(player, board)) {
        playerWinning += 1;
        playerCoin += 20;

        setState(() {
          board = List.filled(9, 0);
        });
      }

      if (board.every((singleBoard) => singleBoard != 0)) {
        setState(() {
          board = List.filled(9, 0);
        });
      }
    });

    await Future.delayed(Duration(milliseconds: 300), () {
      int? winningMove;
      List blockingMoves = [];
      List normalMoves = [];

      for (var i = 0; i < board.length; i++) {
        List demoBoard = List.from(board);

        if (demoBoard[i] != 0) {
          continue;
        }
        demoBoard[i] = computer;

        if (isWin(computer, demoBoard)) {
          winningMove = i;
        }

        demoBoard[i] = player;

        if (isWin(player, demoBoard)) {
          blockingMoves.add(i);
        }

        normalMoves.add(i);
      }

      // var move = winningMove ?? blockingMove ?? normalMove;
      if (winningMove != null) {
        setState(() {
          board[winningMove!] = computer;
        });
      } else if (blockingMoves.isNotEmpty) {
        int move = randomiseList(blockingMoves);
        setState(() {
          board[move] = computer;
        });
      } else if (normalMoves.isNotEmpty) {
        int move = randomiseList(normalMoves);
        setState(() {
          board[move] = computer;
        });
      }
    });

    Future.delayed(Duration(milliseconds: 300), () {
      if (isWin(computer, board)) {
        setState(() {
          computerWinning += 1;
          board = List.filled(9, 0);
        });
      }

      if (board.every((singleBoard) => singleBoard != 0)) {
        setState(() {
          board = List.filled(9, 0);
        });
      }
    });
  }

  randomiseList(List moves) {
    var res = Random().nextInt(moves.length);
    return moves[res];
  }

  bool isWin(int user, List checks) {
    // 0 1 2
    //345
    //678
    //036
    //147
    //258
    //048
    //246
    return (checks[0] == user && checks[1] == user && checks[2] == user) ||
        (checks[3] == user && checks[4] == user && checks[5] == user) ||
        (checks[6] == user && checks[7] == user && checks[8] == user) ||
        (checks[0] == user && checks[3] == user && checks[6] == user) ||
        (checks[1] == user && checks[4] == user && checks[7] == user) ||
        (checks[2] == user && checks[5] == user && checks[8] == user) ||
        (checks[0] == user && checks[4] == user && checks[8] == user) ||
        (checks[2] == user && checks[4] == user && checks[6] == user);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          children: [
            SizedBox(
              height: 450,
              child: GridView(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 20,
                ),
                children: [
                  for (var i = 0; i < board.length; i++)
                    GestureDetector(
                      onTap: () async {
                        if (_timer == null || !_timer!.isActive) {
                          setState(() {
                            status = time > 0
                                ? "The Game is Paused"
                                : "Game Over";
                          });
                          return;
                        }

                        if (board[i] == computer) {
                          setState(() {
                            status = 'Computer has already played here';
                          });
                          return;
                        }
                        if (board[i] == player) {
                          setState(() {
                            status = "You've played here before ";
                          });
                          return;
                        }

                        setState(() {
                          board[i] = player;
                          status = "Computer Turn";
                        });

                        await runComputer();
                        setState(() {
                          status = "Your Turn";
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: board[i] == player
                              ? Colors.green
                              : board[i] == computer
                              ? Colors.red
                              : Colors.amber,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Center(
                          child: Text(
                            board[i] == player
                                ? "O"
                                : board[i] == computer
                                ? "X"
                                : "",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            Spacer(),
            Text(status, style: TextStyle(fontSize: 20)),
            SizedBox(height: 40),
            Text(
              "P:$playerWinning / C:$computerWinning",
              style: TextStyle(fontSize: 20),
            ),
            SizedBox(height: 40),
            Container(
              height: 60,
              decoration: BoxDecoration(
                color: Colors.amber,
                borderRadius: BorderRadius.circular(20),
              ),

              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  InkWell(
                    onTap: () {
                      if (_timer != null && _timer!.isActive) {
                        _timer?.cancel();
                      } else {
                        countDown();
                      }
                      setState(() {});
                    },
                    child: Icon(
                      _timer != null && _timer!.isActive
                          ? Icons.pause
                          : Icons.play_circle,
                      size: 28,
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      _timer?.cancel();
                      setState(() {
                        board = List.filled(9, 0);
                        time = 60;
                        computerWinning = 0;
                        playerWinning = 0;
                        status = "Start the new game";
                      });
                      countDown();
                    },
                    child: Icon(Icons.restore, size: 28),
                  ),
                  Icon(Icons.stop, size: 28),
                  Text("$time", style: TextStyle(fontSize: 20)),
                ],
              ),
            ),
            SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}
