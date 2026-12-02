% Verify the main example, a renumbered graph, and edge cases.
% Usage: run_sfg_mason (with this directory on the MATLAB path).
syms s G1 G2 G3 G4 G5 H1 H2 H3 a b c G H
A = sym(zeros(5));
A(1,[2 4]) = [1 G4];
A(2,[3 5]) = [G1 G5];
A(3,[2 4]) = [-H1 G2];
A(4,[3 4 5]) = [-H3 -H2 G3];

main = report('Five-node graph, symbolic gains', A, 1, 5);
assert(numel(main.paths) == 4 && numel(main.loops) == 3);
assert(isequal(main.nontouchingSets([main.nontouchingSets.order] == 2).loopIds, [1 3]));
assert(allZero(main.deltaK - [1, 1+G2*H3+H2, 1, 1+G1*H1]));
D = (1+G1*H1)*(1+H2) + G2*H3;
N = G1*G2*G3 + G5*(1+G2*H3+H2) + G4*G5*H1*H3 + G3*G4*(1+G1*H1);
assert(allZero(main.delta-D) && allZero(main.transfer-N/D));

oldGains = [G1 G2 G3 G4 G5 H1 H2 H3];
newGains = [1/(s+1) 1/(s+2) 1 1 1 1 1/(s+3) 1];
B = subs(A, oldGains, newGains);
rational = report('Five-node graph, specified gains', B, 1, 5);
T = (s+2)*(3*s^2+15*s+16)/(s^3+9*s^2+24*s+19);
assert(allZero(rational.transfer-T));
assert(allZero(rational.transfer-subs(main.transfer, oldGains, newGains)));

% New node i corresponds to old node p(i).
p = [4 1 5 2 3];
renumbered = report('Five-node graph, renumbered nodes', A(p,p), find(p==1), find(p==5));
assert(allZero(renumbered.transfer-main.transfer));
assert(allZero(renumbered.delta-main.delta));

B = sym(zeros(3));
B(1,2) = G1; B(2,3) = G2; B(1,3) = G3;
test1 = report('Test 1: no loops', B, 1, 3);
assert(numel(test1.paths) == 2 && isempty(test1.loops));
assert(allZero(test1.delta-1) && allZero(test1.transfer-(G1*G2+G3)));

B(1,3) = 0; B(2,2) = -H;
test2 = report('Test 2: self-loop', B, 1, 3);
assert(numel(test2.paths) == 1 && numel(test2.loops) == 1);
assert(isequal(test2.loops(1).nodes, [2 2]));
assert(allZero(test2.delta-(1+H)) && allZero(test2.transfer-G1*G2/(1+H)));

B = diag(sym(ones(1,4)), 1) + diag([0 -a -b -c 0]);
test3 = report('Test 3: three non-touching self-loops', B, 1, 5);
orders = [test3.nontouchingSets.order];
assert(nnz(orders == 2) == 3 && nnz(orders == 3) == 1);
assert(allZero(test3.delta-(1+a)*(1+b)*(1+c)));
assert(allZero(test3.transfer-1/((1+a)*(1+b)*(1+c))));

B = sym(zeros(3));
B(1,2) = 1; B(2,3) = G; B(3,2) = -H;
test4 = report('Test 4: output in a loop', B, 1, 3);
assert(numel(test4.paths) == 1 && isequal(test4.paths(1).nodes, [1 2 3]));
assert(allZero(test4.delta-(1+G*H)) && allZero(test4.transfer-G/(1+G*H)));

B(2,3) = 0; B(3,2) = 0; B(2,2) = -H;
test5 = report('Test 5: no forward path', B, 1, 3);
assert(isempty(test5.paths) && isempty(test5.deltaK));
assert(allZero(test5.delta-(1+H)) && allZero(test5.transfer));

expectError('Test 6a', [0 0; 1 0], 'sfg_mason:IncomingSource');
expectError('Test 6b', [0 1; 0 1], 'sfg_mason:ZeroDelta');
fprintf('\nAll Mason gain formula checks passed.\n');

function out = report(title, A, r, o)
    out = sfg_mason(A, r, o);
    fprintf('\n%s\n', title);
    fprintf('1. Adjacency matrix (r = %d, o = %d)\n', r, o);
    disp(out.A);
    fprintf('2. The input passed validation.\n');
    fprintf('3. Forward paths (%d)\n', numel(out.paths));
    for k = 1:numel(out.paths)
        path = out.paths(k);
        fprintf('   P%d  %s  %s\n', k, mat2str(path.nodes), char(path.gain));
    end
    fprintf('4. Simple loops (%d)\n', numel(out.loops));
    for i = 1:numel(out.loops)
        loop = out.loops(i);
        fprintf('   L%d  %s  nodes %s  %s\n', i, mat2str(loop.nodes), ...
            mat2str(loop.nodeSet), char(loop.gain));
    end
    orders = [out.nontouchingSets.order];
    fprintf('5. Non-touching loop sets of order two or higher\n');
    if ~any(orders >= 2)
        fprintf('   None\n');
    end
    for order = 2:max([1 orders])
        for k = find(orders == order)
            set = out.nontouchingSets(k);
            fprintf('   order %d, loops %s, product %s\n', order, ...
                mat2str(set.loopIds), char(set.gain));
        end
    end
    fprintf('6. Signed contributions to Delta (in addition to 1)\n');
    for order = 1:max([0 orders])
        for k = find(orders == order)
            set = out.nontouchingSets(k);
            fprintf('   order %d, loops %s, signed product %s\n', order, ...
                mat2str(set.loopIds), char((-1)^order*set.gain));
        end
    end
    fprintf('   Delta before simplify = %s\n', char(out.deltaRaw));
    fprintf('   Delta simplified = %s\n', char(out.delta));
    fprintf('7. Path cofactors\n');
    for k = 1:numel(out.paths)
        cofactor = out.cofactors(k);
        fprintf('   P%d  remove %s  retain %s  Delta_k = %s\n', k, ...
            mat2str(cofactor.removed), mat2str(cofactor.remaining), char(out.deltaK(k)));
    end
    fprintf('8. Transfer function and independent checks\n');
    fprintf('   Mason numerator before cancellation = %s\n', char(out.numeratorRaw));
    fprintf('   Transfer numerator = %s\n', char(out.numerator));
    fprintf('   Transfer denominator = %s\n', char(out.denominator));
    fprintf('   Y(s)/R(s) = %s\n', char(out.transfer));
    fprintf('   Node equation result = %s\n', char(out.reference));
    fprintf('   Transfer difference = %s\n', char(out.transferCheck));
    fprintf('   Determinant difference = %s\n', char(out.deltaCheck));
    assert(allZero(out.transferCheck) && allZero(out.deltaCheck));
end

function tf = allZero(x)
    tf = all(isAlways(simplify(x) == 0, 'Unknown', 'false'), 'all');
end

function expectError(title, A, identifier)
    try
        sfg_mason(A, 1, size(A, 1));
    catch exception
        assert(strcmp(exception.identifier, identifier), exception.message);
        fprintf('\n%s: %s\n', title, exception.message);
        return
    end
    error('run_sfg_mason:MissingError', '%s did not produce the required error.', title);
end
