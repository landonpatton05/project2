<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    // POST /api/users  - register
    public function register(Request $request)
    {
        $data = $request->validate([
            'username' => 'required|string|min:3|max:100|unique:users,username',
            'password' => 'required|string|min:6',
        ]);

        $user = User::create([
            'username' => $data['username'],
            'email' => null,
            'password' => Hash::make($data['password']),
            'role' => 'user',
        ]);

        return response()->json(['id' => $user->id], 201);
    }

    // POST /api/login  - login & get token
    public function login(Request $request)
    {
        $data = $request->validate([
            'username' => 'required|string',
            'password' => 'required|string',
        ]);

        $user = User::where('username', $data['username'])->first();

        if (! $user || ! Hash::check($data['password'], $user->password)) {
            return response()->json(['error' => 'invalid credentials'], 401);
        }

        // create Sanctum token
        $token = $user->createToken('api')->plainTextToken;

        return response()->json(['token' => $token]);
    }
}