<?php

namespace App\Http\Controllers;

use App\Models\Item;
use Illuminate\Http\Request;

class ItemController extends Controller
{
    // GET /api/items  - list all items
    public function index()
    {
        $items = Item::with('owner:id,username')
            ->orderBy('created_at', 'desc')
            ->get()
            ->map(function ($item) {
                return [
                    'id' => $item->id,
                    'owner_id' => $item->owner_id,
                    'title' => $item->title,
                    'description' => $item->description,
                    'price' => $item->price,
                    'created_at' => $item->created_at,
                    'owner' => $item->owner?->username,
                ];
            });

        return response()->json($items);
    }

    // GET /api/items/{id} - get one item
    public function show($id)
    {
        $item = Item::with('owner:id,username')->find($id);

        if (! $item) {
            return response()->json(['error' => 'not found'], 404);
        }

        return response()->json([
            'id' => $item->id,
            'owner_id' => $item->owner_id,
            'title' => $item->title,
            'description' => $item->description,
            'price' => $item->price,
            'created_at' => $item->created_at,
            'owner' => $item->owner?->username,
        ]);
    }

    // POST /api/items - create (auth required)
    public function store(Request $request)
    {
        $user = $request->user(); // from Sanctum

        $data = $request->validate([
            'title' => 'required|string|max:255',
            'description' => 'nullable|string',
            'price' => 'required|numeric|min:0',
        ]);

        $item = Item::create([
            'owner_id' => $user->id,
            'title' => $data['title'],
            'description' => $data['description'] ?? null,
            'price' => $data['price'],
        ]);

        return response()->json(['id' => $item->id], 201);
    }

    // PUT /api/items/{id} - update (auth required, owner or admin)
    public function update(Request $request, $id)
    {
        $user = $request->user();

        $item = Item::find($id);

        if (! $item) {
            return response()->json(['error' => 'not found'], 404);
        }

        if ($user->id !== $item->owner_id && $user->role !== 'admin') {
            return response()->json(['error' => 'unauthorized'], 403);
        }

        $data = $request->validate([
            'title' => 'sometimes|required|string|max:255',
            'description' => 'sometimes|nullable|string',
            'price' => 'sometimes|required|numeric|min:0',
        ]);

        $item->update($data);

        return response()->json(['message' => 'updated']);
    }

    // DELETE /api/items/{id} - delete (auth required, owner or admin)
    public function destroy(Request $request, $id)
    {
        $user = $request->user();

        $item = Item::find($id);

        if (! $item) {
            return response()->json(['error' => 'not found'], 404);
        }

        if ($user->id !== $item->owner_id && $user->role !== 'admin') {
            return response()->json(['error' => 'unauthorized'], 403);
        }

        $item->delete();

        return response()->json(['message' => 'deleted']);
    }

    // GET /api/items/search?q=...
    public function search(Request $request)
    {
        $q = $request->query('q', '');

        if ($q === '') {
            return response()->json([]);
        }

        $items = Item::with('owner:id,username')
            ->where('title', 'like', '%' . $q . '%')
            ->orWhere('description', 'like', '%' . $q . '%')
            ->get()
            ->map(function ($item) {
                return [
                    'id' => $item->id,
                    'owner_id' => $item->owner_id,
                    'title' => $item->title,
                    'description' => $item->description,
                    'price' => $item->price,
                    'created_at' => $item->created_at,
                    'owner' => $item->owner?->username,
                ];
            });

        return response()->json($items);
    }
}