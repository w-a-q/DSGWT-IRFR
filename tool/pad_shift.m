
% -------------------------------------------------------------------------
% 消除伪影的安全边界平移 (取代 circshift)
% -------------------------------------------------------------------------
function Xs = pad_shift(X, offset)
    Xs = X;
    if offset(1) == -1
        Xs = [X(2:end,:,:); X(end,:,:)];
    elseif offset(1) == 1
        Xs = [X(1,:,:); X(1:end-1,:,:)];
    elseif offset(2) == -1
        Xs = [X(:,2:end,:), X(:,end,:)];
    elseif offset(2) == 1
        Xs = [X(:,1,:), X(:,1:end-1,:)];
    elseif offset(3) == -1
        Xs = cat(3, X(:,:,2:end), X(:,:,end));
    elseif offset(3) == 1
        Xs = cat(3, X(:,:,1), X(:,:,1:end-1));
    end
end