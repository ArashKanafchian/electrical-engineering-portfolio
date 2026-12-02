function result = sfg_mason(A, r, o)
%SFG_MASON Mason's rule for A(i,j) = gain from node i to node j.
%   A may be a finite numeric matrix or a symbolic matrix of scalar gains.
%   r and o are distinct node indices. Node r must have no incoming edges.
%   The Symbolic Math Toolbox is used for exact gain algebra.

[n, m] = size(A);
if ~ismatrix(A) || n ~= m || n < 2 || ~(isnumeric(A) || isa(A, 'sym'))
    error('sfg_mason:InvalidMatrix', ...
        'A must be a square numeric or symbolic matrix with at least two nodes.');
end
if isnumeric(A) && any(~isfinite(A(:)))
    error('sfg_mason:InvalidMatrix', 'Numeric branch gains must be finite.');
end
validateattributes(r, {'numeric'}, {'scalar','integer','>=',1,'<=',n}, mfilename, 'r');
validateattributes(o, {'numeric'}, {'scalar','integer','>=',1,'<=',n}, mfilename, 'o');
if r == o
    error('sfg_mason:InvalidNodes', 'Input and output nodes must be distinct.');
end

A = simplify(sym(A));
hasEdge = false(n);
for i = 1:n
    for j = 1:n
        hasEdge(i,j) = ~isAlways(A(i,j) == 0, 'Unknown', 'false');
    end
end
if any(hasEdge(:,r))
    error('sfg_mason:IncomingSource', 'The input node must have no incoming branches.');
end

neighbors = cell(n, 1);
for i = 1:n
    neighbors{i} = find(hasEdge(i,:));
end

paths = struct('nodes', {}, 'gain', {});
loops = struct('nodes', {}, 'nodeSet', {}, 'gain', {});
sets = struct('order', {}, 'loopIds', {}, 'gain', {});
findPaths(r, sym(1));
for start = 1:n
    findLoops(start, start, sym(1));
end
findSets(1, [], false(1,n), sym(1));

deltaRaw = determinantFromSets(sets);
delta = simplify(deltaRaw);
if isAlways(delta == 0, 'Unknown', 'false')
    error('sfg_mason:ZeroDelta', 'Mason''s determinant is identically zero.');
end

pathCount = numel(paths);
deltaK = sym(ones(1,pathCount));
cofactors = struct('removed', {}, 'remaining', {});
numeratorRaw = sym(0);
for k = 1:pathCount
    touching = arrayfun(@(loop) any(ismember(loop.nodeSet, paths(k).nodes)), loops);
    keepSet = arrayfun(@(set) ~any(touching(set.loopIds)), sets);
    deltaK(k) = simplify(determinantFromSets(sets(keepSet)));
    cofactors(k) = struct('removed', find(touching), 'remaining', find(~touching));
    numeratorRaw = numeratorRaw + paths(k).gain*deltaK(k);
end

T = simplifyFraction(numeratorRaw/delta);
[numerator, denominator] = numden(T);

% Independent checks using the node equations.
K = sym(eye(n)) - A.';
er = sym(zeros(n,1));
er(r) = 1;
z = K \ er;

result = struct();
result.A = A;
result.r = r;
result.o = o;
result.paths = paths;
result.loops = loops;
result.nontouchingSets = sets;
result.deltaRaw = deltaRaw;
result.delta = delta;
result.cofactors = cofactors;
result.deltaK = deltaK;
result.numeratorRaw = numeratorRaw;
result.numerator = expand(numerator);
result.denominator = expand(denominator);
result.transfer = T;
result.reference = simplify(z(o));
result.transferCheck = simplify(T - z(o));
result.deltaCheck = simplify(delta - det(K));

    function findPaths(nodes, gain)
        current = nodes(end);
        if current == o
            paths(end+1) = struct('nodes', nodes, 'gain', gain);
            return
        end
        for next = neighbors{current}
            if ~ismember(next, nodes)
                findPaths([nodes next], gain*A(current,next));
            end
        end
    end

    function findLoops(startNode, nodes, gain)
        current = nodes(end);
        for next = neighbors{current}
            if next == startNode
                loops(end+1) = struct('nodes', [nodes startNode], ...
                    'nodeSet', sort(nodes), 'gain', gain*A(current,next));
            elseif next > startNode && ~ismember(next, nodes)
                findLoops(startNode, [nodes next], gain*A(current,next));
            end
        end
    end

    function findSets(first, ids, occupied, gain)
        for id = first:numel(loops)
            nodes = loops(id).nodeSet;
            if any(occupied(nodes))
                continue
            end
            nextIds = [ids id];
            nextGain = gain*loops(id).gain;
            nextOccupied = occupied;
            nextOccupied(nodes) = true;
            sets(end+1) = struct('order', numel(nextIds), ...
                'loopIds', nextIds, 'gain', nextGain);
            findSets(id+1, nextIds, nextOccupied, nextGain);
        end
    end
end

function delta = determinantFromSets(sets)
delta = sym(1);
for k = 1:numel(sets)
    delta = delta + (-1)^sets(k).order*sets(k).gain;
end
end
